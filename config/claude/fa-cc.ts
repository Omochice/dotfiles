/**
 * Start Claude Code in a detached zmx session of another repository.
 *
 * Usage: fa-cc.ts TEMPLATE PRESERVED_ENV [--new] OWNER/REPO
 *
 * TEMPLATE is the flake whose template fills a repository created by --new.
 * PRESERVED_ENV lists, separated by spaces, the CLAUDE* variables that the session keeps.
 */

// Only node: modules are used so that the script can move to another runtime.
import { execFileSync } from "node:child_process";
import {
  existsSync,
  mkdirSync,
  readFileSync,
  renameSync,
  rmdirSync,
  rmSync,
  statSync,
  writeFileSync,
} from "node:fs";
import process from "node:process";
import { setTimeout as sleep } from "node:timers/promises";

function run(
  command: string,
  args: string[],
  options: { cwd?: string; env?: Record<string, string | undefined> } = {},
): string {
  return execFileSync(command, args, {
    ...options,
    encoding: "utf8",
    stdio: ["ignore", "pipe", "pipe"],
  });
}

function lines(text: string): string[] {
  return text.split("\n").filter((line) => line !== "");
}

async function trust(path: string): Promise<void> {
  const directory = process.env.CLAUDE_CONFIG_DIR || process.env.HOME;
  const config = `${directory}/.claude.json`;
  // Claude Code holds this same lock directory while it rewrites the file, so neither side drops the other's change.
  const lock = `${config}.lock`;
  const temporary = `${config}.tmp.fa-cc.${process.pid}`;
  for (let tries = 1;; tries++) {
    try {
      mkdirSync(lock);
      break;
    } catch (error) {
      if (tries === 50) {
        throw new Error(`${path} is left untrusted: ${error}`);
      }
      await sleep(200);
    }
  }
  try {
    const content = JSON.parse(readFileSync(config, "utf8"));
    content.projects ??= {};
    content.projects[path] = {
      ...content.projects[path],
      hasTrustDialogAccepted: true,
    };
    // The file holds credentials, and the default mode would let others read the replacement.
    const mode = statSync(config).mode & 0o777;
    writeFileSync(temporary, JSON.stringify(content, null, 2), { mode });
    renameSync(temporary, config);
  } catch (error) {
    throw new Error(`${path} is left untrusted: ${error}`);
  } finally {
    rmSync(temporary, { force: true });
    rmdirSync(lock);
  }
}

async function create(
  repo: string,
  root: string,
  template: string,
): Promise<string> {
  run("ghq", ["create", repo], { env: { ...process.env, GHQ_ROOT: root } });
  const directory = `${root}/github.com/${repo}`;
  const path = run("git", ["-C", directory, "rev-parse", "--show-toplevel"])
    .trim();
  try {
    run("nix", ["flake", "init", "-t", template], { cwd: path });
  } catch (error) {
    throw new Error(
      `${path} was created, but expanding the template of ${template} failed: ${error}`,
    );
  }
  await trust(path);
  return path;
}

function dropParentSessionEnv(preserved: string[]): void {
  if (process.env.CLAUDECODE) {
    // Claude Code disables the editor in the shells it spawns, which would stay in effect in the fish left behind.
    delete process.env.GIT_EDITOR;
    delete process.env.AI_AGENT;
    delete process.env.COREPACK_ENABLE_AUTO_PIN;
  }
  // Passing a reduced env to the child is not enough, because Deno merges it into its own environment.
  for (const name of Object.keys(process.env)) {
    if (name.startsWith("CLAUDE") && !preserved.includes(name)) {
      delete process.env[name];
    }
  }
  // zmx switches the current client instead of creating a session while this is set.
  delete process.env.ZMX_SESSION;
}

async function waitUntilReady(name: string, path: string): Promise<number> {
  let screen = "";
  for (let i = 0; i < 30; i++) {
    await sleep(1000);
    screen = run("zmx", ["history", name, "--screen"]);
    if (/Quick safety check|I trust this folder/.test(screen)) {
      console.log(`untrusted: ${name} waits for the trust prompt of ${path}`);
      return 1;
    }
    if (screen.includes("/remote-control is active")) {
      console.log(`ready: ${name} in ${path}`);
      return 0;
    }
  }
  console.log(`unknown: ${name} did not become ready in 30 seconds\n${screen}`);
  return 1;
}

async function main(): Promise<number> {
  const [template, preserved, ...args] = process.argv.slice(2);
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
  const root = `${process.env.HOME}/ghq`;

  if (lines(run("zmx", ["list", "--short"])).includes(name)) {
    console.log(`exists: ${name}`);
    return 0;
  }

  const found = lines(
    run("ghq", ["list", "--full-path", "--exact", repo], {
      env: { ...process.env, GHQ_ROOT: root },
    }),
  );
  if (isNew && (found.length > 0 || existsSync(`${root}/github.com/${repo}`))) {
    throw new Error(`${repo} already exists`);
  }
  if (!isNew && found.length !== 1) {
    throw new Error(
      `expected exactly one ${repo} in ${root}, found ${found.length}`,
    );
  }
  const path = isNew ? await create(repo, root, template) : found[0];

  dropParentSessionEnv(preserved.split(" "));
  // Running claude directly would end the zmx session together with it.
  const command = `claude --name ${name} --remote-control ${name}`;
  run("zmx", ["attach", name, "fish", "-C", command], { cwd: path });
  return await waitUntilReady(name, path);
}

try {
  process.exitCode = await main();
} catch (error) {
  console.error(`fa-cc: ${error instanceof Error ? error.message : error}`);
  process.exitCode = 1;
}
