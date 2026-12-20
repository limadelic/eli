import { spawnSync as run } from "node:child_process";
import { readFileSync as slurp, realpathSync as canon } from "node:fs";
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

const actual = (path) => canon.native(path);

const first = (path, i, all) =>
  all.findIndex((other) => actual(other) === actual(path)) === i;

const paths = (argv, cwd, home) => sources(argv, cwd, home).filter(first);

const parses = (text) => doc(text).errors.length === 0;

const items = ({ text }) => Object.entries(Object.assign({}, parse(text)));

const readable = (path) =>
  run("test", ["-r", path], { stdio: "inherit" }).status === 0;

const parsed = (path) => {
  const text = slurp(path, "utf8");
  return { path, text, ok: parses(text), why: "does not parse" };
};

const unopened = (path) => ({ path, ok: false, why: "cannot be read" });

const pick = { true: parsed, false: unopened };

const read = (path) => pick[readable(path)](path);

export const layers = (argv, cwd, home) => paths(argv, cwd, home).map(read);

const sound = (stack) => stack.filter(({ ok }) => ok);

export const torn = (stack) => stack.filter(({ ok }) => !ok);

const merged = (stack) =>
  Object.fromEntries(sound(stack).reverse().flatMap(items));

export const load = (stack) => Object.assign({}, defaults, merged(stack));

const dropped = (layer) =>
  items(layer)
    .filter(([id]) => !known.includes(id))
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
