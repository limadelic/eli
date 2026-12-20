import { existsSync as exists, constants, statSync as stat } from "node:fs";
import { access } from "node:fs/promises";

export const real = (path) =>
  [path].filter(exists).some((hit) => !stat(hit).isDirectory());

export const dir = (path) =>
  [path].filter(exists).some((hit) => stat(hit).isDirectory());

export const readable = (path) =>
  access(path, constants.R_OK).then(
    () => true,
    () => false,
  );

const prefix = (parts) => (part, i) =>
  parts.slice(0, parts.length - i).join("/");

export const ancestors = (dir) => {
  const parts = dir.split("/");
  return [...parts.map(prefix(parts)).filter(Boolean), "/"];
};
