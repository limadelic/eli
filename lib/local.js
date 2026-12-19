import { existsSync as exists, statSync as stat } from "node:fs";
import { resolve } from "node:path";

const shape = /^local(?: fork ([^\s/]+))?$/;

const usage = "usage: eli local [fork <name>]";

const file = ([, name]) =>
  resolve(["CLAUDE.local", name, "md"].filter(Boolean).join("."));

const matches = (argv) => [shape.exec(argv.join(" "))].filter(Boolean);

const isfile = (path) =>
  [path].filter(exists).some((hit) => stat(hit).isFile());

const problems = (files) => [
  ...[usage].slice(files.length),
  ...files.filter((path) => !isfile(path)).map((path) => `no file ${path}`),
];

export const quit = (lines) => {
  lines.forEach((line) => console.error(line));
  [lines].filter((rows) => rows.length).forEach(() => process.exit(2));
};

export const local = (argv) => {
  const files = matches(argv).map(file);
  quit(problems(files));
  return files;
};
