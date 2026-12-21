import { hearth } from "./files.js";
import { chain } from "./walls.js";

export const home = (file) => file.startsWith("~/");

const at = (folder, file) => [folder.replace(/\/$/, ""), file].join("/");

const rest = (file) => ({ true: file.slice(2), false: file })[home(file)];

const roots = (folder, file) =>
  ({ true: ["~", hearth()], false: [folder, folder] })[home(file)];

export const place = (folder, file) => at(roots(folder, file)[0], rest(file));

export const nohome = (file) =>
  ({ true: () => hearth() === null, false: () => false })[home(file)]();

const pick = (file, none, some) =>
  ({ true: () => none, false: some })[nohome(file)]();

export const open = (folder, file) =>
  pick(file, null, () => at(roots(folder, file)[1], rest(file)));

export const paths = (folder, file) => ({
  path: place(folder, file),
  fs: open(folder, file),
});

const trail = (folder, file) =>
  pick(file, [], () => chain(roots(folder, file)[1], rest(file)));

const pair = (folder, file) => (path, i) => ({
  path,
  fs: trail(folder, file)[i],
});

export const walk = (folder, file) =>
  chain(roots(folder, file)[0], rest(file)).map(pair(folder, file));
