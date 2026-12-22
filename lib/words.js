import { forked, kindof } from "./targets.js";

const base = { pick: kindof };

const shape = (paths, more) => ({ ...base, paths, ...more });

const localmore = { pick: forked };

const rulewords = ([kind, ...paths]) => shape(paths, { kind });

const skillwords = (paths) => shape(paths, { pick: () => "skill" });

const forkwords = (rest) =>
  shape([], { ...localmore, bare: true, name: rest[1] });

const corewords = (rest) =>
  shape(rest, { ...localmore, bare: rest.length === 0 });

const keywords =
  (key) =>
  ([, ...paths]) =>
    shape(paths, { ...localmore, mode: key });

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

const prwords = () => shape([], { pr: true });

const grammar = {
  local: localwords,
  pr: prwords,
  rules: rulewords,
  skill: skillwords,
};

export const iscommand = (name) => Object.hasOwn(grammar, name);

const patternwords = ([name, ...paths]) =>
  shape(paths, { name, pattern: true });

const pattern = (argv, names) =>
  ({
    true: () => patternwords(argv),
    false: () => shape(argv, {}),
  })[names.includes(argv[0])]();

const word = (argv, names) =>
  ({
    true: () => grammar[argv[0]](argv.slice(1)),
    false: () => pattern(argv, names),
  })[Object.hasOwn(grammar, argv[0])]();

export const parse = (argv, names) => word(argv, names);
