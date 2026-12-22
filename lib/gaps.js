import { real } from "./files.js";
import { fill, labels, misfits } from "./forks.js";
import { patterns } from "./kinds.js";
import { unrowed } from "./orphans.js";
import { open, walk } from "./place.js";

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

const fresh = (table, name) => (label) =>
  Object.entries(table[name]).map(cut(label));

export const slots = (folder, name, stack, all) =>
  labels(folder, name, all).flatMap(fresh(patterns(stack), name));

const islocal = ([kind]) => kind === "local";

const named = ([, file]) => file;

const expected = (table, name, label) =>
  fresh(table, name)(label).filter(islocal).map(named);

const gap =
  (folder, name) =>
  ([kind, file]) => ({
    row: spot(folder, name)([kind, file]),
    dirs: walk(folder, file),
  });

const misses = (folder, name, table, all) =>
  labels(folder, name, all).flatMap((label) => [
    ...misfits(folder, label, expected(table, name, label), all),
    ...fresh(table, name)(label).filter(missing(folder)).map(gap(folder, name)),
  ]);

export const gaps = (folder, name, stack, all, locked) =>
  [patterns(stack)].flatMap((table) => [
    ...unrowed(folder, name, table, all, locked),
    ...misses(folder, name, table, all),
  ]);
