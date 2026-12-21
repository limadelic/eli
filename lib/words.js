import { lists } from "./rules/local/index.js";

const kinds = Object.keys(lists).sort();
const hint = `use ${kinds.slice(0, -1).join(", ")} or ${kinds.at(-1)}`;
const forkre = /^fork [^\s/]+$/;

const flagged = (arg) => /^-./.test(arg);

const flaguse =
  "usage: eli takes no flags, use local, rules, skill or <pattern>";

const shape = (command, paths, usage) => ({ command, paths, usage });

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

const rulewords = ([kind, ...paths]) => ({
  ...shape("rules", paths, rulelines(kind, paths)),
  kind,
});

const skillline = (paths) =>
  [paths].filter((list) => !list.length).map(() => "usage: skill needs a path");

const skillwords = (paths) => shape("skill", paths, skillline(paths));

const localline = (rest) =>
  [rest]
    .filter((list) => !forkre.test(list.join(" ")))
    .map(() => "usage: eli local [fork <name>]");

const forkwords = (rest) => ({
  ...shape("local", [], localline(rest)),
  name: rest[1],
});

const localwords = (rest) =>
  ({
    true: () => forkwords(rest),
    false: () => shape("local", rest, []),
  })[rest[0] === "fork"]();

const grammar = {
  local: localwords,
  rules: rulewords,
  skill: skillwords,
};

export const iscommand = (name) => Object.hasOwn(grammar, name);

const patternwords = ([name, ...paths]) => ({
  ...shape("pattern", paths, []),
  name,
});

const pattern = (argv, names) =>
  ({
    true: () => patternwords(argv),
    false: () => shape("lint", argv, []),
  })[names.includes(argv[0])]();

const word = (argv, names) =>
  ({
    true: () => grammar[argv[0]](argv.slice(1)),
    false: () => pattern(argv, names),
  })[Object.hasOwn(grammar, argv[0])]();

export const parse = (argv, names) =>
  ({
    true: () => shape("usage", [], [flaguse]),
    false: () => word(argv, names),
  })[argv.some(flagged)]();
