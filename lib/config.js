import { readFileSync as slurp, realpathSync as canon } from "node:fs";
import { join } from "node:path";
import { parse } from "yaml";
import { ancestors, readable, real } from "./files.js";
import { rules } from "./rules/index.js";
import { flaw } from "./shape.js";
import { valid } from "./values.js";

const file = ".eli.yml";

const ids = Object.keys(rules);

const keys = [...ids, "branches", "global"];

const defaults = Object.fromEntries([
  ...Object.entries(rules).map(([id, rule]) => [id, rule.value]),
  ["branches", []],
]);

const present = (path) => [path].filter(real);

const project = (cwd) =>
  ancestors(cwd).flatMap((dir) => present(join(dir, file)));
const skill = (root) => present(join(root, ".claude", "skills", file));

const sources = (cwd, home) => [
  ...project(cwd),
  ...[home].filter(Boolean).flatMap(skill),
];

const actual = (path) => canon.native(path);

const first = (path, i, all) =>
  all.findIndex((other) => actual(other) === actual(path)) === i;

const paths = (cwd, home) => sources(cwd, home).filter(first);

const items = ({ text }) => Object.entries(Object.assign({}, parse(text)));

const message = ([, why]) => why;

const reason = (broke) => [broke].filter(Boolean).map(message).at(0);

const parsed = (path) => {
  const text = slurp(path, "utf8");
  const broke = flaw(text);
  return { path, text, ok: broke === undefined, why: reason(broke) };
};

const unopened = (path) => ({ path, ok: false, why: "cannot be read" });

const pick = { true: parsed, false: unopened };

const read = async (path) => pick[await readable(path)](path);

export const layers = (cwd, home) => Promise.all(paths(cwd, home).map(read));

const sound = (stack) => stack.filter(({ ok }) => ok);

export const torn = (stack) => stack.filter(({ ok }) => !ok);

const merged = (stack) =>
  Object.fromEntries(sound(stack).reverse().flatMap(items));

export const load = (stack) => Object.assign({}, defaults, merged(stack));

const dropped = (layer) =>
  items(layer)
    .filter(([id]) => ![...keys, "patterns"].includes(id))
    .map(([id]) => ({ path: layer.path, id }));

export const unknown = (stack) => sound(stack).flatMap(dropped);

const checked = (layer) =>
  items(layer)
    .filter(([id]) => keys.includes(id))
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
