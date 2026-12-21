import { parse } from "yaml";

const kinds = ["agent", "claude", "local", "skill"];

export const isobj = (value) =>
  Object.prototype.toString.call(value) === "[object Object]";

const unknown = (name, kind) =>
  `patterns: ${name} unknown kind "${kind}", use agent, claude, local or skill`;

const notpath = (name, kind) => `patterns: ${name}.${kind} is not a path`;

const badpath = (file) => [typeof file !== "string", file === ""].some(Boolean);

const first = (rows) =>
  rows
    .filter(([test]) => test)
    .slice(0, 1)
    .map(([, text]) => text);

const pair = (name, [kind, file]) =>
  first([
    [!kinds.includes(kind), unknown(name, kind)],
    [badpath(file), notpath(name, kind)],
  ]);

const entry = {
  true: (name, value) => Object.entries(value).flatMap((kv) => pair(name, kv)),
  false: (name) => [`patterns: ${name} is not a map`],
};

const named = ([name, value]) => entry[isobj(value)](name, value);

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
