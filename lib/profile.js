import { kindof } from "./targets.js";
import { after, blank, dashed, flaglike, flags } from "./flags.js";

const profiles = ["skill", "local"];
const hint = "use skill or local";

const absent = (flag, use) => [
  (name) => name === undefined,
  () => `usage: ${flag} needs a value, ${use}`,
];

const unlisted = (label, known, use) => [
  (name) => ![undefined, ...known].includes(name),
  (name) => `usage: unknown ${label} ${JSON.stringify(name)}, ${use}`,
];

const judge = (flag, label, known, use) => (name) =>
  [absent(flag, use), unlisted(label, known, use)]
    .filter(([test]) => test(name))
    .map(([, message]) => message(name));

const [unset, lack] = absent("--config", "use a yml file");

const profile = after("--profile");
const rule = after("--rules");
const config = after("--config");
const profilecheck = judge("--profile", "profile", profiles, hint);
const rulecheck = judge("--rules", "rules profile", ["local"], "use local");
const lacking = (name) => [unset, dashed, blank].some((test) => test(name));
const configcheck = (name) => [name].filter(lacking).map(lack);

const fix = "use --config, --pattern, --profile or --rules";
const stray = (arg) => `usage: unknown flag ${JSON.stringify(arg)}, ${fix}`;
const unvalued = (argv) =>
  argv.filter((arg, i) => !flags.includes(argv[i - 1]));
const flagged = (argv) =>
  unvalued(argv)
    .filter(flaglike)
    .filter((arg) => !flags.includes(arg))
    .map(stray);

const checks = (argv) => [
  ...profile(argv).flatMap(profilecheck),
  ...rule(argv).flatMap(rulecheck),
  ...config(argv).flatMap(configcheck),
];

export const misuse = (argv) => [...flagged(argv), ...checks(argv)];

export const forked = (file) =>
  ({ true: "fork", false: "core" })[kindof(file) === "fork"];

const named = (argv, file) =>
  [profile(argv)[0], kindof(file)].find((name) => name !== undefined);

export const choose = (argv, file) =>
  ({
    true: () => forked(file),
    false: () => named(argv, file),
  })[profile(argv)[0] === "local"]();
