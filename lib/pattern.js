import { basename, resolve } from "node:path";
import { dir, real } from "./files.js";
import { after, dashed } from "./flags.js";
import { halted } from "./complain.js";
import { quit } from "./quit.js";
import { index } from "./forks.js";
import { gaps, slots } from "./gaps.js";
import { known, sorted } from "./kinds.js";
import { pinned, reach } from "./orphans.js";
import { place, open, paths } from "./place.js";
import { split } from "./unread.js";

const named = (argv) => after("--pattern")(argv)[0];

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

const none = (names, word) =>
  [names]
    .filter((list) => !list.length)
    .map(() => `usage: ${word} needs a folder`);

const faults = (argv, names, stack) =>
  [value(argv, stack), clash(argv), notdirs(names), unnamed(names)]
    .filter((list) => list.length)
    .slice(0, 1)
    .flat();

const held = (folder, name, stack) =>
  slots(folder, name, stack)
    .filter(([, file]) => real(open(folder, file)))
    .map(([kind, file]) => ({ kind, ...paths(folder, file) }));

const reached = (folder) => open(folder, index);

const looked = (folder) => real(reached(folder));

const usesfork = (argv) => named(argv) === "fork";

const gated = (argv, names) =>
  ({ true: () => names.filter(looked), false: () => [] })[usesfork(argv)]();

const shown = (folder) => place(folder, index);

const dirs = async (argv, names, stack) =>
  (await split({ true: names, false: [] }[usesfork(argv)], reach(stack))).bad;

export const sealed = async (argv, names, stack) => [
  ...(await split(gated(argv, names), reached)).bad.map(shown),
  ...(await dirs(argv, names, stack)).map(pinned(stack)),
];

const barred = (locked) => (folder) =>
  [folder, shown(folder)].some((path) => locked.includes(path));

const free = (names, stack, locked) =>
  names
    .filter(() => !halted(stack))
    .filter((folder) => !barred(locked)(folder));

const each = (argv, names, stack, locked) => (fn) =>
  free(names, stack, locked).flatMap((f) => fn(f, named(argv), stack, locked));

export const solo = (argv, names, stack, locked, word) => {
  [faults(argv, names, stack), none(names, word)].forEach(quit);
  const run = each(argv, names, stack, locked);
  return { gaps: run(gaps), files: run(held) };
};
