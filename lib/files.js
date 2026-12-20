import { existsSync as exists, statSync as stat } from "node:fs";

export const real = (path) =>
  [path].filter(exists).some((hit) => !stat(hit).isDirectory());

const prefix = (parts) => (part, i) =>
  parts.slice(0, parts.length - i).join("/");

export const ancestors = (dir) => {
  const parts = dir.split("/");
  return [...parts.map(prefix(parts)).filter(Boolean), "/"];
};
