import { readdirSync as listing } from "node:fs";
import { basename, dirname, join, relative, resolve } from "node:path";
import { dir, real } from "./files.js";
import { forks, index } from "./forks.js";
import { patterns } from "./kinds.js";
import { home } from "./place.js";

const escape = (text) => text.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

const matcher = (template) =>
  new RegExp(
    `^${basename(template).split("{name}").map(escape).join("([^/]+)")}$`,
  );

const template = (stack) => patterns(stack).fork.local;

const others = (stack) =>
  Object.entries(patterns(stack).fork)
    .filter(([kind]) => kind !== "local")
    .map(([, value]) => matcher(value));

const skipped = (skip) => (file) =>
  [file]
    .filter((name) => name !== index)
    .filter((name) => !skip.some((re) => re.test(name)));

const kept = (stack) => skipped(others(stack));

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

const candidates = (dirpath, stack) =>
  files(dirpath)
    .flatMap(kept(stack))
    .flatMap(named(matcher(template(stack))));

const row =
  (folder) =>
  ({ file }) => ({
    row: `${folder} fork/local ${file} has no row`,
    dirs: [],
  });

const rowed = (folder) => forks(folder).map(({ name }) => name);

export const pinned = (stack) => (folder) =>
  ({
    true: () => join(folder, dirname(template(stack))),
    false: () => folder,
  })[scope(folder, template(stack)).length > 0]();

const scan = (folder, stack) =>
  scope(folder, template(stack))
    .flatMap((dirpath) => candidates(dirpath, stack))
    .filter(({ name }) => !rowed(folder).includes(name))
    .map(row(folder));

const orphans = (folder, stack, locked) =>
  ({
    true: () => [],
    false: () => scan(folder, stack),
  })[locked.includes(pinned(stack)(folder))]();

export const unrowed = (folder, name, stack, locked) =>
  ({
    true: () => orphans(folder, stack, locked),
    false: () => [],
  })[name === "fork"]();
