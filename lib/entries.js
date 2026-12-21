import { parse } from "yaml";
import { commands } from "./words.js";

const kinds = ["agent", "claude", "local", "skill"];

export const isobj = (value) =>
  Object.prototype.toString.call(value) === "[object Object]";

const unknown = (name, kind) =>
  `patterns: ${name} unknown kind "${kind}", use agent, claude, local or skill`;

const notpath = (name, kind) => `patterns: ${name}.${kind} is not a path`;

const onetime = (name) => `patterns: ${name}.local must have {name} one time`;

const badpath = (file) => [typeof file !== "string", file === ""].some(Boolean);

const slots = (file) => String(file).split("{name}").length === 2;

const lacks = (kind, file) =>
  ({ true: () => !slots(file), false: () => false })[kind === "local"]();

const first = (rows) =>
  rows
    .filter(([test]) => test)
    .slice(0, 1)
    .map(([, text]) => text);

const checks = (name, kind, file) => [
  [!kinds.includes(kind), unknown(name, kind)],
  [badpath(file), notpath(name, kind)],
  [lacks(kind, file), onetime(name)],
];

const pair = (name, [kind, file]) => first(checks(name, kind, file));

const entry = {
  true: (name, value) => Object.entries(value).flatMap((kv) => pair(name, kv)),
  false: (name) => [`patterns: ${name} is not a map`],
};

const named = ([name, value]) =>
  ({
    true: () => [`patterns: ${name} is a command word`],
    false: () => entry[isobj(value)](name, value),
  })[commands.includes(name)]();

const whole = {
  true: (value) => Object.entries(value).flatMap(named),
  false: () => ["patterns: is not a map"],
};

const faults = (config) =>
  [config.patterns]
    .filter(() => "patterns" in config)
    .flatMap((value) => whole[isobj(value)](value));

const issues = ({ path, text }) =>
  faults(Object.assign({}, parse(text))).map((why) => ({ path, why }));

export const faulty = (stack) => stack.filter(({ ok }) => ok).flatMap(issues);

const sound = (pair) => named(pair).length === 0;

export const clean = (map) =>
  Object.fromEntries(Object.entries(Object(map)).filter(sound));
