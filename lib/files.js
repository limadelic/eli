import { existsSync as exists, statSync as stat } from "node:fs";

export const isfile = (path) =>
  [path].filter(exists).some((hit) => stat(hit).isFile());
