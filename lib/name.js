import { basename, dirname, resolve } from "node:path";

const folder = (file) => basename(dirname(resolve(file)));

const skill = (file) => basename(file) === "SKILL.md";

const outside = (name) => /[^a-z0-9-]/.test(name);

const colon = (name) => name.includes(":");

const dash = (name) => name.startsWith("-");

const apart = (raw, file) =>
  [raw]
    .filter((name) => name !== folder(file))
    .map(() => `${raw} is not its folder ${folder(file)}`);

const says = (test, words) => (raw) =>
  [raw].filter(test).map(() => `${raw} ${words}`);

const kinds = {
  true: {
    checks: [
      apart,
      says(outside, "has a character other than a-z, 0-9 and dash"),
    ],
  },
  false: {
    checks: [says(colon, "has a colon"), says(dash, "starts with a dash")],
  },
};

export const rule = (file) => kinds[skill(file)];

export const kind = (file) => ["agent", "skill"][Number(skill(file))];
