import { readFileSync as slurp } from "node:fs";
import { basename, resolve } from "node:path";
import { real } from "./files.js";
import { open } from "./place.js";
import { locals, owned, read } from "./rules/local/section.js";

const index = "CLAUDE.local.md";
const pair = /^- (.+?): /;

const text = (folder) =>
  [open(folder, index)]
    .filter(real)
    .map((path) => slurp(path, "utf8"))
    .join("");

const named = ({ row }) =>
  [pair.exec(row)].filter(Boolean).map(([, name]) => name);

export const forks = (folder) =>
  owned(locals)(read(text(folder))).flatMap(named);

export const fill = (label) => (file) => file.replaceAll("{name}", () => label);

export const labels = (folder, name) =>
  ({
    true: () => forks(folder),
    false: () => [basename(resolve(folder))],
  })[name === "fork"]();
