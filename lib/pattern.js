import { basename, resolve } from "node:path";
import { dir, real } from "./files.js";
import { after, dashed } from "./flags.js";
import { halted } from "./complain.js";
import { quit } from "./quit.js";
import { fill, labels } from "./forks.js";
import { known, patterns, sorted } from "./kinds.js";
import { open, paths, walk } from "./place.js";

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

const none = (names) =>
  [names]
    .filter((list) => !list.length)
    .map(() => "usage: --pattern needs a folder");

const faults = (argv, names, stack) =>
  [value(argv, stack), clash(argv), notdirs(names), unnamed(names), none(names)]
    .filter((list) => list.length)
    .slice(0, 1)
    .flat();

const missing =
  (folder) =>
  ([, file]) =>
    !real(open(folder, file));

const spot =
  (folder, name) =>
  ([kind, file]) =>
    `${folder} ${name}/${kind} has no file ${file}`;

const cut =
  (label) =>
  ([kind, file]) => [kind, fill(label)(file)];

const slots = (folder, name, stack) =>
  labels(folder, name).flatMap((label) =>
    Object.entries(patterns(stack)[name]).map(cut(label)),
  );

const gap =
  (folder, name) =>
  ([kind, file]) => ({
    row: spot(folder, name)([kind, file]),
    dirs: walk(folder, file),
  });

const gaps = (folder, name, stack) =>
  slots(folder, name, stack).filter(missing(folder)).map(gap(folder, name));

const held = (folder, name, stack) =>
  slots(folder, name, stack)
    .filter(([, file]) => real(open(folder, file)))
    .map(([kind, file]) => ({ kind, ...paths(folder, file) }));

const each = (argv, names, stack) => (fn) =>
  names.filter(() => !halted(stack)).flatMap((f) => fn(f, named(argv), stack));

export const solo = (argv, names, stack) => {
  quit(faults(argv, names, stack));
  const run = each(argv, names, stack);
  return { gaps: run(gaps), files: run(held) };
};
