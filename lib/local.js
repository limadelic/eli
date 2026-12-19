import { existsSync as present } from "node:fs";
import { resolve } from "node:path";

const shape = /^local(?: fork ([^\s/]+))?$/;

const usage = "usage: eli local [fork <name>]";

const file = ([, name]) =>
  ["CLAUDE.local", name, "md"].filter(Boolean).join(".");

const matches = (argv) => [shape.exec(argv.join(" "))].filter(Boolean);

const problems = (files) => [
  ...[usage].slice(files.length),
  ...files.filter((path) => !present(path)).map((path) => `no file ${path}`),
];

const quit = (line) => {
  console.error(line);
  process.exit(2);
};

export const local = (argv) => {
  const files = matches(argv).map(file);
  problems(files).forEach(quit);
  return files.map((path) => resolve(path));
};
