import { readdirSync as listing } from "node:fs";
import { basename, dirname, join, relative, resolve } from "node:path";
import { dir, real } from "./files.js";
import { forks, index, usesfork } from "./forks.js";
import { patterns } from "./kinds.js";
import { home } from "./place.js";

const escape = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

const matcher = (template) =>
  new RegExp(
    `^${basename(template).split("{name}").map(escape).join("([^/]+)")}$`,
  );

const template = (stack) => patterns(stack).fork.local;

const others = (fork) =>
  Object.entries(fork)
    .filter(([kind]) => kind !== "local")
    .map(([, value]) => matcher(value));

const skipped = (skip) => (file) =>
  [file]
    .filter((name) => name !== index)
    .filter((name) => !skip.some((re) => re.test(name)));

const scope = (folder, file) =>
  [resolve(folder, dirname(file))]
    .filter(() => !home(file))
    .filter((path) => relative(resolve(folder), path).split("/")[0] !== "..")
    .filter(dir);

export const reach = (stack) => (folder) =>
  [...scope(folder, template(stack)), folder][0];

const named = (re) => (file) =>
  [re.exec(file)].filter(Boolean).map(([, name]) => ({ file, name }));

const files = (dirpath) =>
  listing(dirpath).filter((file) => real(join(dirpath, file)));

const candidates = (dirpath, pattern, skip) =>
  files(dirpath).flatMap(skipped(skip)).flatMap(named(pattern));

const row =
  (folder) =>
  ({ file }) => ({
    row: `${folder} fork/local ${file} has no row`,
    dirs: [],
  });

const rowed = (folder) => forks(folder).map(({ name }) => name);

const pin = (folder, file) =>
  ({
    true: () => join(folder, dirname(file)),
    false: () => folder,
  })[scope(folder, file).length > 0]();

export const pinned = (stack) => (folder) => pin(folder, template(stack));

const kinds = (fork) => ({
  file: fork.local,
  pattern: matcher(fork.local),
  skip: others(fork),
});

const sweep = (folder, { file, pattern, skip }, rows) =>
  scope(folder, file)
    .flatMap((dirpath) => candidates(dirpath, pattern, skip))
    .filter(({ name }) => !rows.includes(name))
    .map(row(folder));

const scan = (folder, stack) =>
  sweep(folder, kinds(patterns(stack).fork), rowed(folder));

const orphans = (folder, stack, locked) =>
  ({
    true: () => [],
    false: () => scan(folder, stack),
  })[locked.includes(pinned(stack)(folder))]();

export const unrowed = (folder, name, stack, locked) =>
  ({
    false: () => [],
    true: () => orphans(folder, stack, locked),
  })[usesfork(name)]();
