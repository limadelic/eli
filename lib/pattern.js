import { basename, join, resolve } from "node:path";
import { dir, real } from "./files.js";
import { after, dashed } from "./flags.js";
import { quit } from "./quit.js";
import { pooled } from "./pool.js";

const named = (argv) => after("--pattern")(argv)[0];

const builtin = {
  solo: {
    claude: "CLAUDE.md",
    skill: ".claude/skills/{name}/SKILL.md",
    agent: ".claude/agents/{name}.md",
  },
};

const patterns = (stack) => Object.assign({}, builtin, pooled(stack));

const known = (stack) => Object.keys(patterns(stack));

const sorted = (stack) => known(stack).sort().join(", ");

const lacking = (name) =>
  [(arg) => arg === undefined, dashed].some((test) => test(name));

const absent = (stack) => [
  lacking,
  () => `usage: --pattern needs a value, use ${sorted(stack)}`,
];

const unlisted = (stack) => [
  (name) => !known(stack).includes(name),
  (name) =>
    `usage: unknown pattern ${JSON.stringify(name)}, use ${sorted(stack)}`,
];

const value = (argv, stack) =>
  [absent(stack), unlisted(stack)]
    .filter(([test]) => test(named(argv)))
    .slice(0, 1)
    .map(([, text]) => text(named(argv)));

const clash = (argv) =>
  ["--profile", "--rules"]
    .filter((flag) => argv.includes(flag))
    .map((flag) => `usage: --pattern cannot be used with ${flag}`);

const notdirs = (names) =>
  names
    .filter((arg) => !dir(arg))
    .map((arg) => `usage: ${arg} is not a folder`);

const unnamed = (names) =>
  names
    .filter((folder) => !basename(resolve(folder)))
    .map(() => "usage: --pattern needs a named folder");

const none = (names) =>
  [names]
    .filter((list) => !list.length)
    .map(() => "usage: --pattern needs a folder");

const faults = (argv, names, stack) =>
  [value(argv, stack), clash(argv), notdirs(names), unnamed(names), none(names)]
    .filter((list) => list.length)
    .slice(0, 1)
    .flat();

const fill = (folder) => (file) =>
  file.replaceAll("{name}", () => basename(resolve(folder)));

const missing =
  (folder) =>
  ([, file]) =>
    !real(join(folder, file));

const spot =
  (folder, name) =>
  ([kind, file]) =>
    `${folder} ${name}/${kind} has no file ${file}`;

const slots = (folder, name, stack) =>
  Object.entries(patterns(stack)[name]).map(([kind, file]) => [
    kind,
    fill(folder)(file),
  ]);
const gaps = (folder, name, stack) =>
  slots(folder, name, stack).filter(missing(folder)).map(spot(folder, name));
const at = (folder, file) => [folder.replace(/\/$/, ""), file].join("/");

const held = (folder, name, stack) =>
  slots(folder, name, stack)
    .filter(([, file]) => real(join(folder, file)))
    .map(([kind, file]) => ({ kind, path: at(folder, file) }));

export const solo = (argv, names, stack) => {
  quit(faults(argv, names, stack));
  const each = (fn) => names.flatMap((f) => fn(f, named(argv), stack));
  return { rows: each(gaps), files: each(held) };
};
