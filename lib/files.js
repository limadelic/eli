import {
  existsSync as exists,
  constants,
  realpathSync as realpath,
  statSync as stat,
} from "node:fs";
import { access } from "node:fs/promises";
import { homedir } from "node:os";

export const canon = (path) =>
  ({ true: () => realpath(path), false: () => path })[exists(path)]();

const nohome = "/nohome";

export const hearth = () =>
  ({ true: () => canon(homedir()), false: () => nohome })[homedir() !== ""]();

export const real = (path) =>
  [path].filter(exists).some((hit) => !stat(hit).isDirectory());

export const dir = (path) =>
  [path].filter(exists).some((hit) => stat(hit).isDirectory());

const modes = {
  true: constants.R_OK | constants.X_OK,
  false: constants.R_OK,
};

const mode = (path) => modes[dir(path)];

export const readable = (path) =>
  access(path, mode(path)).then(
    () => true,
    () => false,
  );

const prefix = (parts) => (part, i) =>
  parts.slice(0, parts.length - i).join("/");

export const ancestors = (dir) => {
  const parts = dir.split("/");
  return [...parts.map(prefix(parts)).filter(Boolean), "/"];
};
