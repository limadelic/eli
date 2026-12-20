import { basename, dirname, resolve } from "node:path";

const outside = /[^a-z0-9-]/;

const folder = (file) => basename(dirname(resolve(file)));

export const skill = (file) => basename(file) === "SKILL.md";

const apart = (raw, file) =>
  [raw]
    .filter((name) => name !== folder(file))
    .map(() => `${raw} is not its folder ${folder(file)}`);

const chars = (raw) =>
  [raw]
    .filter((name) => outside.test(name))
    .map(() => `${raw} has a character other than a-z, 0-9 and dash`);

export const named = (file, raw) => [...apart(raw, file), ...chars(raw)];
