import { forked, kindof } from "./targets.js";
import { rulelines } from "./rules/usage.js";

const forkre = /^fork [^\s/]+$/;

const flagged = (arg) => /^-./.test(arg);

const flaguse =
  "usage: eli takes no flags, use local, rules, skill or <pattern>";

const base = { pick: kindof };

const shape = (paths, line, more) => ({ ...base, paths, usage: line, ...more });

const localmore = { pick: forked };

const rulewords = ([kind, ...paths]) =>
  shape(paths, rulelines(kind, paths), { kind });

const skillline = (paths) =>
  [paths].filter((list) => !list.length).map(() => "usage: skill needs a path");

const skillwords = (paths) =>
  shape(paths, skillline(paths), { pick: () => "skill" });

const localline = (rest) =>
  [rest]
    .filter((list) => !forkre.test(list.join(" ")))
    .map(() => "usage: eli local [fork <name>]");

const forkwords = (rest) =>
  shape([], localline(rest), { ...localmore, bare: true, name: rest[1] });

const corewords = (rest) =>
  shape(rest, [], { ...localmore, bare: rest.length === 0 });

const usage = (key, paths) =>
  [paths]
    .filter((list) => !list.length)
    .map(() => `usage: eli local ${key} <paths>`);

const keywords =
  (key) =>
  ([, ...paths]) =>
    shape(paths, usage(key, paths), { ...localmore, mode: key });

const subs = {
  fork: forkwords,
  role: keywords("role"),
  gig: keywords("gig"),
};

const localwords = (rest) =>
  ({
    true: () => subs[rest[0]](rest),
    false: () => corewords(rest),
  })[Object.hasOwn(subs, rest[0])]();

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
