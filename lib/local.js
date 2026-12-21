import { resolve } from "node:path";
import { real } from "./files.js";
import { nofile, quit } from "./quit.js";
import { session } from "./words.js";

const shape = /^(?:fork ([^\s/]+))?$/;

const usage = "usage: eli local [fork <name>]";

const file = ([, name]) =>
  resolve(["CLAUDE.local", name, "md"].filter(Boolean).join("."));

const matches = (argv) =>
  [argv]
    .filter(session)
    .map((args) => shape.exec(args.slice(1).join(" ")))
    .filter(Boolean);

const problems = (files) => [
  ...[usage].slice(files.length),
  ...files.filter((path) => !real(path)).map(nofile),
];

export const local = (argv) => {
  const files = matches(argv).map(file);
  quit(problems(files));
  return files;
};
