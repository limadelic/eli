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

const fresh = (name, stack) => (label) =>
  Object.entries(patterns(stack)[name]).map(cut(label));

export const slots = (folder, name, stack) =>
  labels(folder, name).flatMap(fresh(name, stack));

const islocal = ([kind]) => kind === "local";

const named = ([, file]) => file;

const expected = (name, stack, label) =>
  fresh(name, stack)(label).filter(islocal).map(named);

const gap =
  (folder, name) =>
  ([kind, file]) => ({
    row: spot(folder, name)([kind, file]),
    dirs: walk(folder, file),
  });

const misses = (folder, name, stack) =>
  labels(folder, name).flatMap((label) => [
    ...misfits(folder, name, label, expected(name, stack, label)),
    ...fresh(name, stack)(label).filter(missing(folder)).map(gap(folder, name)),
  ]);

export const gaps = (folder, name, stack, locked) => [
  ...unrowed(folder, name, stack, locked),
  ...misses(folder, name, stack),
];
