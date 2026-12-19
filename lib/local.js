import { resolve } from "node:path";
import { isfile } from "./files.js";
import { nofile, quit } from "./quit.js";

const shape = /^local(?: fork ([^\s/]+))?$/;

const usage = "usage: eli local [fork <name>]";

const file = ([, name]) =>
  resolve(["CLAUDE.local", name, "md"].filter(Boolean).join("."));

const matches = (argv) => [shape.exec(argv.join(" "))].filter(Boolean);

const problems = (files) => [
  ...[usage].slice(files.length),
  ...files.filter((path) => !isfile(path)).map(nofile),
];

export const local = (argv) => {
  const files = matches(argv).map(file);
  quit(problems(files));
  return files;
};
