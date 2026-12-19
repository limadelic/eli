import { islocal } from "./targets.js";

const profiles = ["skill", "local"];
const hint = "use skill or local";
const kinds = { true: "local", false: "skill" };

const values = (flag) => (argv) =>
  argv
    .map((arg, i) => [arg, argv[i + 1]])
    .filter(([arg]) => arg === flag)
    .map(([, value]) => value);

const absent = (flag, use) => [
  (name) => name === undefined,
  () => `usage: ${flag} needs a value, ${use}`,
];

const unknown = (label, known, use) => [
  (name) => ![undefined, ...known].includes(name),
  (name) => `usage: unknown ${label} ${JSON.stringify(name)}, ${use}`,
];

const judge = (flag, label, known, use) => (name) =>
  [absent(flag, use), unknown(label, known, use)]
    .filter(([test]) => test(name))
    .map(([, message]) => message(name));

const [unset, lack] = absent("--config", "use a yml file");

const profile = values("--profile");
const rule = values("--rules");
const config = values("--config");
const profilecheck = judge("--profile", "profile", profiles, hint);
const rulecheck = judge("--rules", "rules profile", ["local"], "use local");
const dashed = (name) => name.startsWith("--");
const lacking = (name) => [unset, dashed].some((test) => test(name));
const configcheck = (name) => [name].filter(lacking).map(lack);

const known = ["--config", "--profile", "--rules"];
const fix = "use --config, --profile or --rules";
const unvalued = (argv) =>
  argv.filter((arg, i) => !known.includes(argv[i - 1]));
const stray = (arg) => `usage: unknown flag ${JSON.stringify(arg)}, ${fix}`;
const flagged = (argv) =>
  unvalued(argv)
    .filter(dashed)
    .filter((arg) => !known.includes(arg))
    .map(stray);

const checks = (argv) => [
  ...profile(argv).flatMap(profilecheck),
  ...rule(argv).flatMap(rulecheck),
  ...config(argv).flatMap(configcheck),
];

export const misuse = (argv) => [...flagged(argv), ...checks(argv)];

export const choose = (argv, file) =>
  [profile(argv)[0], kinds[islocal(file)]].find((name) => name !== undefined);
