import { realpathSync as canon } from "node:fs";
import { homedir } from "node:os";
import { chain } from "./walls.js";

export const home = (file) => file.startsWith("~/");

const at = (folder, file) => [folder.replace(/\/$/, ""), file].join("/");

const rest = (file) => ({ true: file.slice(2), false: file })[home(file)];

const roots = (folder, file) =>
  ({ true: ["~", canon(homedir())], false: [folder, folder] })[home(file)];

export const place = (folder, file) => at(roots(folder, file)[0], rest(file));

export const open = (folder, file) => at(roots(folder, file)[1], rest(file));

export const paths = (folder, file) => ({
  path: place(folder, file),
  fs: open(folder, file),
});

const pair = (folder, file) => (path, i) => ({
  path,
  fs: chain(roots(folder, file)[1], rest(file))[i],
});

export const walk = (folder, file) =>
  chain(roots(folder, file)[0], rest(file)).map(pair(folder, file));
