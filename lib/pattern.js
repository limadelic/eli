import { real } from "./files.js";
import { halted } from "./complain.js";
import { index, indexed, usesfork } from "./forks.js";
import { gaps, slots } from "./gaps.js";
import { patterns } from "./kinds.js";
import { pinned, reach } from "./orphans.js";
import { place, open, paths } from "./place.js";
import { split } from "./unread.js";
import { forked } from "./targets.js";

const localkind = (name, file) =>
  ({ true: () => "fork", false: () => forked(file) })[usesfork(name)]();

const kindfor = (name, kind, file) =>
  ({ true: () => localkind(name, file), false: () => kind })[
    kind === "local"
  ]();

const entry = (folder, name) => (kind, file) => ({
  kind: kindfor(name, kind, file),
  ...paths(folder, file),
});

const held = (folder, name, stack, all) =>
  slots(folder, name, stack, all)
    .filter(([, file]) => real(open(folder, file)))
    .map(([kind, file]) => entry(folder, name)(kind, file));

const reached = (folder) => open(folder, index);

const looked = (folder) => real(reached(folder));

const gated = (name, names) =>
  ({ true: () => names.filter(looked), false: () => [] })[usesfork(name)]();

const shown = (folder) => place(folder, index);

const dirs = async (name, names, table) =>
  (await split({ true: names, false: [] }[usesfork(name)], reach(table))).bad;

const pins = async (name, names, table) =>
  (await dirs(name, names, table)).map(pinned(table));

export const sealed = async (name, names, stack) => [
  ...(await split(gated(name, names), reached)).bad.map(shown),
  ...(await pins(name, names, patterns(stack))),
];

const barred = (locked) => (folder) =>
  [folder, shown(folder)].some((path) => locked.includes(path));

const free = (names, stack, locked) =>
  names
    .filter(() => !halted(stack))
    .filter((folder) => !barred(locked)(folder));

const each = (name, names, stack, locked) => (fn) =>
  free(names, stack, locked).flatMap((f) =>
    fn(f, name, stack, indexed(f, name), locked),
  );

export const solo = (name, names, stack, locked) => {
  const run = each(name, names, stack, locked);
  return { gaps: run(gaps), files: run(held) };
};
