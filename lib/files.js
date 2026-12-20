import { existsSync as exists, statSync as stat } from "node:fs";

export const real = (path) =>
  [path].filter(exists).some((hit) => !stat(hit).isDirectory());
