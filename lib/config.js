import { readFileSync as slurp } from "node:fs";
import { join, resolve } from "node:path";
import { parse, parseDocument as doc } from "yaml";
import { after, dashed } from "./flags.js";
import { ancestors, real } from "./files.js";
import { rules } from "./rules/index.js";
import { valid } from "./values.js";

const file = ".eli.yml";

const known = Object.keys(rules);

const defaults = Object.fromEntries(
  Object.entries(rules).map(([id, rule]) => [id, rule.value]),
);

const exists = (path) => [path].filter(real);

const given = (argv) =>
  after("--config")(argv)
    .filter((arg) => arg !== undefined)
    .filter((arg) => !dashed(arg));

const existing = (argv, cwd) =>
  given(argv)
    .map((path) => resolve(cwd, path))
    .filter(real);

export const lost = (argv, cwd) =>
  given(argv).filter((path) => !real(resolve(cwd, path)));

const project = (cwd) =>
  ancestors(cwd).flatMap((dir) => exists(join(dir, file)));

const sources = (argv, cwd, home) => [
  ...existing(argv, cwd),
  ...project(cwd),
  ...exists(join(home, ".claude", "skills", file)),
];

const paths = (argv, cwd, home) => [...new Set(sources(argv, cwd, home))];

const sound = (path) => doc(slurp(path, "utf8")).errors.length === 0;

export const torn = (argv, cwd, home) =>
  paths(argv, cwd, home).filter((path) => !sound(path));

const read = (path) => Object.assign({}, parse(slurp(path, "utf8")));

const layers = (argv, cwd, home) =>
  paths(argv, cwd, home)
    .filter(sound)
    .map((path) => ({ path, pairs: Object.entries(read(path)) }));

const entries = ({ pairs }) => pairs;

const merged = (argv, cwd, home) =>
  Object.fromEntries(layers(argv, cwd, home).reverse().flatMap(entries));

export const load = (argv, cwd, home) =>
  Object.assign({}, defaults, merged(argv, cwd, home));

const dropped = ({ path, pairs }) =>
  pairs.filter(([id]) => !known.includes(id)).map(([id]) => ({ path, id }));

export const unknown = (argv, cwd, home) =>
  layers(argv, cwd, home).flatMap(dropped);

const checked = ({ path, pairs }) =>
  pairs
    .filter(([id]) => known.includes(id))
    .filter(([id, value]) => !valid(id, value))
    .map(([id, value]) => ({ path, id, value }));

export const invalid = (argv, cwd, home) =>
  layers(argv, cwd, home).flatMap(checked);

const setting = (settings, [id, { check }]) => ({
  id,
  check,
  max: settings[id],
});

export const configure = (settings) =>
  Object.entries(rules).map((pair) => setting(settings, pair));
