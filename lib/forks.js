import {
  existsSync as exists,
  readFileSync as slurp,
  readdirSync as listing,
  realpathSync as canon,
} from "node:fs";
import { basename, isAbsolute as absolute, resolve } from "node:path";
import { real } from "./files.js";
import { home, open } from "./place.js";
import { locals, owned, read } from "./rules/local/section.js";

export const index = "CLAUDE.local.md";
const pair = /^- (.+?): (.*)$/;

const text = (folder) =>
  [open(folder, index)]
    .filter(real)
    .map((path) => slurp(path, "utf8"))
    .join("");

const named = ({ row }) =>
  [pair.exec(row)].filter(Boolean).map(([, name, path]) => ({ name, path }));

const first = (fork, i, all) =>
  all.findIndex(({ name }) => name === fork.name) === i;

export const forks = (folder) =>
  owned(locals)(read(text(folder)))
    .flatMap(named)
    .filter(first);

export const fill = (label) => (file) => file.replaceAll("{name}", () => label);

const note = (folder, name, path) => (file) => ({
  row: `${folder} fork/local ${name} is ${path}, not ${reach(folder, file)}`,
  dirs: [],
});

const same = (path, expected) =>
  ({
    true: () => canon(path) === canon(expected),
    false: () => resolve(path) === resolve(expected),
  })[[path, expected].every(exists)]();

const reach = (folder, file) =>
  ({
    true: () => open(folder, file),
    false: () => resolve(folder, file),
  })[home(file)]();

const fits = (path, expected) =>
  ({
    true: () => same(path, expected),
    false: () => false,
  })[absolute(path)]();

const aim = (folder, path) => (file) =>
  [file].filter(() => !fits(path, reach(folder, file)));

const misfit =
  (folder, files) =>
  ({ name, path }) =>
    files.flatMap(aim(folder, path)).map(note(folder, name, path));

const found = (folder, label, files) =>
  forks(folder)
    .filter((fork) => fork.name === label)
    .flatMap(misfit(folder, files));

export const misfits = (folder, name, label, files) =>
  ({
    true: () => found(folder, label, files),
    false: () => [],
  })[name === "fork"]();

export const labels = (folder, name) =>
  ({
    true: () => forks(folder).map((fork) => fork.name),
    false: () => [basename(resolve(folder))],
  })[name === "fork"]();

const stray = /^CLAUDE\.local\.(.+)\.md$/;

const rowed = (folder) => forks(folder).map(({ name }) => name);

const miss = (folder, file) => `${folder} fork/local ${file} has no row`;

const lacks = (folder, rows) => (file) =>
  [stray.exec(file)]
    .filter(Boolean)
    .filter(([, name]) => !rows.includes(name))
    .map(() => ({ row: miss(folder, file), dirs: [] }));

export const unrowed = (folder, name) =>
  ({
    true: () => listing(folder).flatMap(lacks(folder, rowed(folder))),
    false: () => [],
  })[name === "fork"]();
