/**
 * Verify that config/omniwm/action-ids.json still lists every hotkey action of the packaged OmniWM.
 *
 * OmniWM refuses a settings file whose `hotkeys` array omits an action it knows about: it moves the file to settings.toml.corrupt and falls back to its own defaults, silently discarding the configured bindings.
 * Because renovate bumps nixpkgs unattended, that would first be noticed as keyboard shortcuts having stopped working.
 * Failing here instead keeps the breakage inside the update.
 *
 * The ids are re-derived from OmniWM's own sources at the packaged tag rather than from a copy, so a newly added action is detected even when it is generated inside a loop.
 */
import { Command } from "jsr:@cliffy/command@1.3.1";

const CATALOG_DIRECTORY = "Sources/OmniWM/Core/Input";

// Loop bounds such as `ScratchpadIndex.range` live outside the catalog, and
// ScratchpadIndex forwards its range to IPCScratchpadSlots, so every type on
// that chain has to be read for the bounds to resolve.
const DECLARATION_PATHS = [
  "Sources/OmniWM/Core/Workspace/ScratchpadIndex.swift",
  "Sources/OmniWMAutomation/ScratchpadSlots.swift",
  "Sources/OmniWMAutomation/IPCVisibleContainerCounts.swift",
  "Sources/OmniWMAutomation/IPCCommandValues.swift",
  "Sources/OmniWMIPC/IPCModels.swift",
];

// An identifier is only taken when a `static let` string constant resolves it;
// any other identifier, such as `id: id` or a parameter type, is not an action id.
const ID_DECLARATION =
  /\bid(?::|\s*=)\s*(?:"([^"]+)"(?:\s*\+\s*(\w+))?|([A-Za-z_]\w*)\s*,)/;

function enumRawValues(
  name: string,
  declarations: string,
): string[] | undefined {
  const body = declarations.match(
    new RegExp(
      `\\benum\\s+${name}\\s*:\\s*String\\b[^{]*\\{([\\s\\S]*?)\\n\\}`,
    ),
  );
  if (!body) return undefined;
  return body[1].split("\n")
    .map((line) => line.match(/^\s*case\s+(.+)$/)?.[1])
    .filter((cases) => cases !== undefined)
    .flatMap((cases) => cases.split(","))
    .map((entry) => {
      const [name, raw] = entry.split("=").map((part) => part.trim());
      return raw === undefined ? name : raw.replace(/^"|"$/g, "");
    });
}

function resolveTemplates(
  declaration: RegExpMatchArray,
  extended: string | undefined,
  declarations: string,
): string[] {
  const [, literal, suffix, identifier] = declaration;
  if (identifier !== undefined) {
    const constant = declarations.match(
      new RegExp(`\\bstatic\\s+let\\s+${identifier}\\s*=\\s*"([^"]+)"`),
    );
    return constant ? [constant[1]] : [];
  }
  if (suffix === undefined) return [literal];
  const values = suffix === "rawValue" && extended !== undefined
    ? enumRawValues(extended, declarations)
    : undefined;
  if (!values) {
    throw new Error(
      `Unresolvable action id expression: "${literal}" + ${suffix}`,
    );
  }
  return values.map((value) => literal + value);
}

type Range = { readonly start: number; readonly end: number };

function parseRange(
  expression: string,
  declarations: string,
): Range | undefined {
  const literal = expression.match(/^(\d+)\s*(\.\.\.|\.\.<)\s*(\d+)$/);
  if (literal) {
    const start = Number(literal[1]);
    const last = Number(literal[3]);
    return { start, end: literal[2] === "..." ? last : last - 1 };
  }
  if (expression === "digitCodes.enumerated()") {
    const array = declarations.match(
      /digitCodes:\s*\[UInt32\]\s*=\s*\[([^\]]*)\]/,
    );
    if (!array) return undefined;
    const count = array[1].split(",").filter((entry) => entry.trim() !== "")
      .length;
    return { start: 0, end: count - 1 };
  }
  // Several types declare a member named `range`, so a qualified name is
  // looked up inside its own type rather than by the member name alone.
  const qualified = expression.match(/^(\w+)\.(\w+)$/);
  if (qualified) {
    const [, type, member] = qualified;
    const body = declarations.match(
      new RegExp(
        `\\b(?:enum|struct)\\s+${type}\\b[^{]*\\{([\\s\\S]*?)\\n\\}`,
      ),
    );
    const value = body?.[1].match(
      new RegExp(`\\bstatic\\s+let\\s+${member}\\s*=\\s*(.+)`),
    );
    return value ? parseRange(value[1].trim(), declarations) : undefined;
  }
  if (!/^\w+$/.test(expression)) return undefined;
  const declaration = declarations.match(
    new RegExp(
      `\\b${expression}\\s*=\\s*(\\d+)\\s*(\\.\\.\\.|\\.\\.<)\\s*(\\d+)`,
    ),
  );
  if (declaration) {
    const last = Number(declaration[3]);
    return {
      start: Number(declaration[1]),
      end: declaration[2] === "..." ? last : last - 1,
    };
  }
  return undefined;
}

/** Collect the hotkey action ids an OmniWM settings file must list. */
export function collectActionIds(
  source: string,
  declarations: string = source,
): string[] {
  const lines = source.split("\n");
  const loops: { variable: string; range?: Range; depth: number }[] = [];
  const ids = new Set<string>();
  let depth = 0;

  let extended: string | undefined;

  for (const [index, line] of lines.entries()) {
    extended = line.match(/^extension\s+(\w+)/)?.[1] ?? extended;
    const header = line.match(
      /for\s+(?:\(\s*(\w+)\s*,[^)]*\)|(\w+))\s+in\s+(.+?)\s*\{/,
    );
    if (header) {
      const variable = header[1] ?? header[2];
      const range = parseRange(header[3], declarations);
      loops.push({ variable, range, depth });
    }

    const declaration = line.match(ID_DECLARATION);
    if (declaration) {
      const followUp = lines.slice(index + 1, index + 9);
      const body = followUp.slice(
        0,
        followUp.findIndex((entry) => ID_DECLARATION.test(entry)) + 1 ||
          undefined,
      );
      if (!body.some((entry) => entry.includes("visibility: .unassignable"))) {
        for (
          const template of resolveTemplates(
            declaration,
            extended,
            declarations,
          )
        ) {
          for (const id of expand(template, loops)) ids.add(id);
        }
      }
    }

    depth += (line.match(/\{/g) ?? []).length -
      (line.match(/\}/g) ?? []).length;
    while (loops.length > 0 && loops[loops.length - 1].depth >= depth) {
      loops.pop();
    }
  }

  return [...ids].sort();
}

function expand(
  template: string,
  loops: readonly { variable: string; range?: Range }[],
): string[] {
  const interpolation = template.match(/\\\((\w+)\)/);
  if (!interpolation) return [template];
  const loop = loops.find((entry) => entry.variable === interpolation[1]);
  if (!loop) return [];
  const { range } = loop;
  if (!range) {
    throw new Error(
      `Unresolvable loop range for interpolated action id: ${template}`,
    );
  }
  const values = Array.from(
    { length: range.end - range.start + 1 },
    (_, offset) => range.start + offset,
  );
  return values.flatMap((value) =>
    expand(template.replace(/\\\(\w+\)/, String(value)), loops)
  );
}

async function fetchGitHub(url: string): Promise<Response> {
  const token = Deno.env.get("GITHUB_TOKEN");
  const response = await fetch(url, {
    headers: token ? { Authorization: `Bearer ${token}` } : {},
  });
  if (!response.ok) {
    throw new Error(`Failed to fetch ${url}: ${response.status}`);
  }
  return response;
}

async function fetchSource(version: string, path: string): Promise<string> {
  const response = await fetchGitHub(
    `https://raw.githubusercontent.com/BarutSRB/OmniWM/v${version}/${path}`,
  );
  return await response.text();
}

async function listSwiftFiles(
  version: string,
  directory: string,
): Promise<string[]> {
  const response = await fetchGitHub(
    `https://api.github.com/repos/BarutSRB/OmniWM/contents/${directory}?ref=v${version}`,
  );
  const entries = await response.json() as { type: string; path: string }[];
  return entries
    .filter((entry) => entry.type === "file" && entry.path.endsWith(".swift"))
    .map((entry) => entry.path);
}

async function main(version: string, listPath: string): Promise<void> {
  const expected = JSON.parse(await Deno.readTextFile(listPath)) as string[];
  const catalogs = await Promise.all(
    (await listSwiftFiles(version, CATALOG_DIRECTORY)).map((path) =>
      fetchSource(version, path)
    ),
  );
  const extra = await Promise.all(
    DECLARATION_PATHS.map((path) => fetchSource(version, path)),
  );
  const declarations = [...catalogs, ...extra].join("\n");
  const actual = [
    ...new Set(
      catalogs.flatMap((catalog) => collectActionIds(catalog, declarations)),
    ),
  ].sort();

  const missing = actual.filter((id) => !expected.includes(id));
  const retired = expected.filter((id) => !actual.includes(id));
  if (missing.length === 0 && retired.length === 0) {
    console.log(`OmniWM ${version}: ${actual.length} action ids match.`);
    return;
  }

  for (const id of missing) console.error(`missing from ${listPath}: ${id}`);
  for (const id of retired) console.error(`no longer an action: ${id}`);
  console.error(
    `Update ${listPath}, then assign or leave unassigned the new actions.`,
  );
  Deno.exit(1);
}

if (import.meta.main) {
  await new Command()
    .name("omniwm-action-ids")
    .description(
      "Check the recorded OmniWM action ids against a released version",
    )
    .option(
      "--version-tag <version:string>",
      "OmniWM version to check against",
      {
        required: true,
      },
    )
    .option("--list <path:string>", "Path to action-ids.json", {
      default: "config/omniwm/action-ids.json",
    })
    .action(({ versionTag, list }) => main(versionTag, list))
    .parse(Deno.args);
}
