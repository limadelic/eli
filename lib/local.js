import { statSync as stat } from "node:fs";
import { resolve } from "node:path";

const shape = /^local(?: fork ([^\s/]+))?$/;

const usage = "usage: eli local [fork <name>]";

const file = ([, name]) =>
  resolve(["CLAUDE.local", name, "md"].filter(Boolean).join("."));

const matches = (argv) => [shape.exec(argv.join(" "))].filter(Boolean);

const isfile = (path) =>
  [stat(path, { throwIfNoEntry: false })]
    .filter(Boolean)
    .some((hit) => hit.isFile());

const problems = (files) => [
  ...[usage].slice(files.length),
  ...files.filter((path) => !isfile(path)).map((path) => `no file ${path}`),
];

const quit = (line) => {
  console.error(line);
  process.exit(2);
};

export const local = (argv) => {
  const files = matches(argv).map(file);
  problems(files).forEach(quit);
  return files;
};
