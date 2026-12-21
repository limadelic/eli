import { forked, kindof } from "./targets.js";
import { lists } from "./rules/local/index.js";

const kinds = Object.keys(lists).sort();
const hint = `use ${kinds.slice(0, -1).join(", ")} or ${kinds.at(-1)}`;
const forkre = /^fork [^\s/]+$/;

const flagged = (arg) => /^-./.test(arg);

const flaguse =
  "usage: eli takes no flags, use local, rules, skill or <pattern>";

const base = { pick: kindof, profiled: false };

const shape = (paths, usage, more) => ({ ...base, paths, usage, ...more });

const localmore = { profiled: true, pick: forked };

const lacks = (kind) =>
  [kind]
    .filter((name) => name === undefined)
    .map(() => `usage: rules needs a kind, ${hint}`);

const unknown = (name) => ![undefined, ...kinds].includes(name);

const kindline = (name) =>
  `usage: unknown rules kind ${JSON.stringify(name)}, ${hint}`;

const unlisted = (kind) => [kind].filter(unknown).map(kindline);

const extra = (paths) =>
  [paths]
    .filter((list) => list.length)
    .map(() => "usage: rules takes no files");

const rulelines = (kind, paths) => [
  ...lacks(kind),
  ...unlisted(kind),
  ...extra(paths),
];

const rulewords = ([kind, ...paths]) =>
  shape(paths, rulelines(kind, paths), { kind, show: true });

const skillline = (paths) =>
  [paths].filter((list) => !list.length).map(() => "usage: skill needs a path");

const skillwords = (paths) =>
  shape(paths, skillline(paths), { profiled: true, pick: () => "skill" });

const localline = (rest) =>
  [rest]
    .filter((list) => !forkre.test(list.join(" ")))
    .map(() => "usage: eli local [fork <name>]");

const forkwords = (rest) =>
  shape([], localline(rest), { ...localmore, bare: true, name: rest[1] });

const corewords = (rest) =>
  shape(rest, [], { ...localmore, bare: rest.length === 0 });

const localwords = (rest) =>
  ({
    true: () => forkwords(rest),
    false: () => corewords(rest),
  })[rest[0] === "fork"]();

const grammar = {
  local: localwords,
  rules: rulewords,
  skill: skillwords,
};

export const iscommand = (name) => Object.hasOwn(grammar, name);

const patternwords = ([name, ...paths]) =>
  shape(paths, [], { name, pattern: true });

const pattern = (argv, names) =>
  ({
    true: () => patternwords(argv),
    false: () => shape(argv, []),
  })[names.includes(argv[0])]();

const word = (argv, names) =>
  ({
    true: () => grammar[argv[0]](argv.slice(1)),
    false: () => pattern(argv, names),
  })[Object.hasOwn(grammar, argv[0])]();

export const parse = (argv, names) =>
  ({
    true: () => shape([], [flaguse]),
    false: () => word(argv, names),
  })[argv.some(flagged)]();
