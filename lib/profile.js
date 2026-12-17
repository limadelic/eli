import { islocal } from "./targets.js";

const flag = "--profile";
const profiles = ["skill", "local"];
const hint = "use skill or local";
const kinds = { true: "local", false: "skill" };

const values = (argv) =>
  argv
    .map((arg, i) => [arg, argv[i + 1]])
    .filter(([arg]) => arg === flag)
    .map(([, value]) => value);

const checks = [
  [
    (name) => name === undefined,
    () => `usage: --profile needs a value, ${hint}`,
  ],
  [
    (name) => ![undefined, ...profiles].includes(name),
    (name) => `usage: unknown profile ${JSON.stringify(name)}, ${hint}`,
  ],
];

const complaints = (name) =>
  checks.filter(([test]) => test(name)).map(([, message]) => message(name));

export const misuse = (argv) => values(argv).flatMap(complaints);

export const choose = (argv, file) =>
  [values(argv)[0], kinds[islocal(file)]].find((name) => name !== undefined);
