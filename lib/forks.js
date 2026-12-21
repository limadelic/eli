import {
  existsSync as present,
  readFileSync as load,
  realpathSync as canon,
} from "node:fs";
import { basename, isAbsolute as absolute, resolve } from "node:path";
import { real } from "./files.js";
import { home, nohome, open, place } from "./place.js";
import { localshead, owned, read } from "./rules/local/section.js";

export const index = "CLAUDE.local.md";
export const usesfork = (name) => name === "fork";
const pair = /^- (.+?): (.*)$/;

const contents = (folder) =>
  [open(folder, index)]
    .filter(real)
    .map((path) => load(path, "utf8"))
    .join("");

const named = ({ row }) =>
  [pair.exec(row)].filter(Boolean).map(([, name, path]) => ({ name, path }));

const first = (fork, i, all) =>
  all.findIndex(({ name }) => name === fork.name) === i;

export const forks = (folder) =>
  owned(localshead)(read(contents(folder)))
    .flatMap(named)
    .filter(first);

export const fill = (label) => (file) => file.replaceAll("{name}", () => label);

const shown = (folder, file) =>
  ({
    true: () => place(folder, file),
    false: () => reach(folder, file),
  })[nohome(file)]();

const note = (folder, name, path) => (file) => ({
  row: `${folder} fork/local ${name} is ${path}, not ${shown(folder, file)}`,
  dirs: [],
});

const same = (path, expected) =>
  ({
    true: () => canon(path) === canon(expected),
    false: () => resolve(path) === resolve(expected),
  })[[path, expected].every(present)]();

const reach = (folder, file) =>
  ({
    true: () => open(folder, file),
    false: () => resolve(folder, file),
  })[home(file)]();

const exact = (path) => (hit) =>
  ({
    true: () => same(path, hit),
    false: () => false,
  })[absolute(path)]();

const fits = (path, expected) => [expected].filter(Boolean).some(exact(path));

const aim = (folder, path) => (file) =>
  [file].filter(() => !fits(path, reach(folder, file)));

const misfit =
  (folder, files) =>
  ({ name, path }) =>
    files.flatMap(aim(folder, path)).map(note(folder, name, path));

export const misfits = (folder, label, files, all) =>
  all.filter((fork) => fork.name === label).flatMap(misfit(folder, files));

export const onfork = (name, yes) =>
  ({
    true: yes,
    false: () => [],
  })[usesfork(name)]();

export const indexed = (folder, name) => onfork(name, () => forks(folder));

export const labels = (folder, name, all) =>
  ({
    true: () => all.map((fork) => fork.name),
    false: () => [basename(resolve(folder))],
  })[usesfork(name)]();
