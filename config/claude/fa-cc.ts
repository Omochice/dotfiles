/**
 * Start Claude Code in a detached felis session of another repository.
 *
 * Usage: fa-cc.ts TEMPLATE PRESERVED_ENV [--new] OWNER/REPO
 *
 * TEMPLATE is the flake whose template fills a repository created by --new.
 * PRESERVED_ENV lists, separated by spaces, the CLAUDE* variables that the session keeps.
 */

async function run(
  command: string,
  args: string[],
  options: Pick<Deno.CommandOptions, "cwd" | "env" | "clearEnv"> = {},
): Promise<string> {
  const { success, stdout, stderr } = await new Deno.Command(command, {
    ...options,
    args,
    stdin: "null",
  }).output();
  const decoder = new TextDecoder();
  if (!success) {
    throw new Error(
      `${command} ${args.join(" ")} failed: ${decoder.decode(stderr).trim()}`,
    );
  }
  return decoder.decode(stdout);
}

function lines(text: string): string[] {
  return text.split("\n").filter((line) => line !== "");
}

function sleep(milliseconds: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, milliseconds));
}

async function exists(path: string): Promise<boolean> {
  try {
    await Deno.lstat(path);
    return true;
  } catch (error) {
    if (error instanceof Deno.errors.NotFound) {
      return false;
    }
    throw error;
  }
}

async function lock(path: string): Promise<void> {
  for (let tries = 1;; tries++) {
    try {
      return await Deno.mkdir(path);
    } catch (error) {
      if (tries === 50) {
        throw error;
      }
      await sleep(200);
    }
  }
}

async function trust(path: string): Promise<void> {
  const directory = Deno.env.get("CLAUDE_CONFIG_DIR") || Deno.env.get("HOME");
  const config = `${directory}/.claude.json`;
  // Claude Code holds this same lock directory while it rewrites the file, so neither side drops the other's change.
  const lockDirectory = `${config}.lock`;
  await lock(lockDirectory);
  try {
    const content = JSON.parse(await Deno.readTextFile(config));
    content.projects ??= {};
    content.projects[path] = {
      ...content.projects[path],
      hasTrustDialogAccepted: true,
    };
    const temporary = `${config}.tmp.fa-cc.${Deno.pid}`;
    // The file holds credentials, and the default mode would let others read the replacement.
    await Deno.writeTextFile(temporary, JSON.stringify(content, null, 2), {
      mode: 0o600,
    });
    await Deno.rename(temporary, config);
  } finally {
    await Deno.remove(lockDirectory);
  }
}

async function create(
  repo: string,
  root: string,
  template: string,
): Promise<string> {
  await run("ghq", ["create", repo], { env: { GHQ_ROOT: root } });
  const directory = `${root}/github.com/${repo}`;
  const path =
    (await run("git", ["-C", directory, "rev-parse", "--show-toplevel"]))
      .trim();
  try {
    await run("nix", ["flake", "init", "-t", template], { cwd: path });
    await trust(path);
  } catch (error) {
    throw new Error(`${path} was created but is left untrusted: ${error}`);
  }
  return path;
}

function sessionEnv(preserved: string[]): Record<string, string> {
  const env = Deno.env.toObject();
  if (env.CLAUDECODE) {
    // Claude Code disables the editor in the shells it spawns, which would stay in effect in the fish left behind.
    delete env.GIT_EDITOR;
    delete env.AI_AGENT;
    delete env.COREPACK_ENABLE_AUTO_PIN;
  }
  return Object.fromEntries(
    Object.entries(env).filter(([name]) =>
      !name.startsWith("CLAUDE") || preserved.includes(name)
    ),
  );
}

async function findSession(tag: string): Promise<string | undefined> {
  let output: string;
  try {
    output = await run("felis", [
      "sessions",
      "list",
      "--tag",
      tag,
      "--format",
      "json",
    ]);
  } catch (error) {
    // Listing never starts a daemon, and without one there is no session.
    if (
      error instanceof Error && error.message.includes("daemon_unreachable")
    ) {
      return undefined;
    }
    throw error;
  }
  const { sessions }: { sessions: { id: string; exited?: boolean }[] } = JSON
    .parse(output);
  return sessions.find((session) => !session.exited)?.id;
}

async function waitUntilReady(
  id: string,
  name: string,
  path: string,
): Promise<number> {
  let screen = "";
  for (let i = 0; i < 30; i++) {
    await sleep(1000);
    screen = await run("felis", ["sessions", "capture", id]);
    if (/Quick safety check|I trust this folder/.test(screen)) {
      console.log(
        `untrusted: ${name} (${id}) waits for the trust prompt of ${path}`,
      );
      return 1;
    }
    if (screen.includes("/remote-control is active")) {
      console.log(`ready: ${name} (${id}) in ${path}`);
      return 0;
    }
  }
  console.log(
    `unknown: ${name} (${id}) did not become ready in 30 seconds\n${screen}`,
  );
  return 1;
}

async function main(): Promise<number> {
  const [template, preserved, ...args] = Deno.args;
  const isNew = args[0] === "--new";
  const [repo = "", ...rest] = isNew ? args.slice(1) : args;
  if (
    rest.length > 0 ||
    !/^[A-Za-z0-9][A-Za-z0-9-]*\/(?!\.{1,2}$)[A-Za-z0-9_.-]+$/.test(repo)
  ) {
    console.error("usage: fa-cc [--new] <owner>/<repo>");
    return 2;
  }
  const name = `${repo.replace("/", "-")}-cc`;
  // The other ghq root holds the plugin manager's clones, where the same repository can exist a second time.
  const root = `${Deno.env.get("HOME")}/ghq`;

  const existing = await findSession(name);
  if (existing !== undefined) {
    console.log(`exists: ${name} (${existing})`);
    return 0;
  }

  const found = lines(
    await run("ghq", ["list", "--full-path", "--exact", repo], {
      env: { GHQ_ROOT: root },
    }),
  );
  if (
    isNew && (found.length > 0 || await exists(`${root}/github.com/${repo}`))
  ) {
    throw new Error(`${repo} already exists`);
  }
  if (!isNew && found.length !== 1) {
    throw new Error(
      `expected exactly one ${repo} in ${root}, found ${found.length}`,
    );
  }
  const path = isNew ? await create(repo, root, template) : found[0];

  // Running claude directly would end the felis session together with it.
  // fish has no job control while it runs -C, so Ctrl-Z could not hand the terminal back to it.
  const command = [
    "status job-control full",
    `claude --name ${name} --remote-control ${name}`,
    "status job-control interactive",
  ].join("; ");
  const id = (await run("felis", [
    "sessions",
    "spawn",
    "--cwd",
    path,
    "--tag",
    name,
    "--",
    "fish",
    "-C",
    command,
  ], {
    clearEnv: true,
    env: sessionEnv(preserved.split(" ")),
  })).trim();
  return await waitUntilReady(id, name, path);
}

try {
  Deno.exitCode = await main();
} catch (error) {
  console.error(`fa-cc: ${error instanceof Error ? error.message : error}`);
  Deno.exitCode = 1;
}
