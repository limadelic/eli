import { readFileSync as slurp, realpathSync as canon } from "node:fs";
import { join, resolve } from "node:path";
import { parse } from "yaml";
import { after, blank, dashed } from "./flags.js";
import { ancestors, readable, real } from "./files.js";
import { rules } from "./rules/index.js";
import { flaw } from "./shape.js";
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
const skill = (root) => exists(join(root, ".claude", "skills", file));

const sources = (argv, cwd, home) => [
  ...existing(argv, cwd),
  ...project(cwd),
  ...[home].filter(Boolean).flatMap(skill),
];

const actual = (path) => canon.native(path);

const first = (path, i, all) =>
  all.findIndex((other) => actual(other) === actual(path)) === i;

const paths = (argv, cwd, home) => sources(argv, cwd, home).filter(first);

const items = ({ text }) => Object.entries(Object.assign({}, parse(text)));

const parsed = (path) => {
  const text = slurp(path, "utf8");
  const broke = flaw(text);
  return { path, text, ok: broke === undefined, why: Object(broke)[1] };
};

const unopened = (path) => ({ path, ok: false, why: "cannot be read" });

const pick = { true: parsed, false: unopened };

const read = async (path) => pick[await readable(path)](path);

const reads = { true: () => [], false: paths };

export const layers = (argv, cwd, home) =>
  Promise.all(reads[given(argv).some(blank)](argv, cwd, home).map(read));

const sound = (stack) => stack.filter(({ ok }) => ok);

export const torn = (stack) => stack.filter(({ ok }) => !ok);

const merged = (stack) =>
  Object.fromEntries(sound(stack).reverse().flatMap(items));

export const load = (stack) => Object.assign({}, defaults, merged(stack));

const dropped = (layer) =>
  items(layer)
    .filter(([id]) => ![...known, "patterns"].includes(id))
    .map(([id]) => ({ path: layer.path, id }));

export const unknown = (stack) => sound(stack).flatMap(dropped);

const checked = (layer) =>
  items(layer)
    .filter(([id]) => known.includes(id))
    .filter(([id, value]) => !valid(id, value))
    .map(([id, value]) => ({ path: layer.path, id, value }));

export const invalid = (stack) => sound(stack).flatMap(checked);

const setting = (settings, [id, { check }]) => ({
  id,
  check,
  max: settings[id],
});

export const configure = (settings) =>
  Object.entries(rules).map((pair) => setting(settings, pair));
