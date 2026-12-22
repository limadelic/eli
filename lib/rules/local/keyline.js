import { hit, read, ruled } from "./section.js";

const pattern = (key) => new RegExp(`^- ${key}: \\S`);

export const lines = (key, text) =>
  read(text).filter(({ row }) =>
    [ruled(row), pattern(key).test(row)].every(Boolean),
  );

const rule = (key, only) =>
  `- Only ${only} local has a ${key} line, ` +
  `and it must have one (eli local ${key}).`;

const check = (key, only) => (text) =>
  lines(key, text).map(({ line }) => hit(line, `only ${only} has a ${key}`));

export const localid = (name) => `local/${name}`;

export const needed = (key) => (text) =>
  [lines(key, text)]
    .filter((list) => !list.length)
    .map(() => ({ id: localid(key), ...hit(1, `needs a ${key} line`) }));

export const keyline = (key, only) => ({
  rule: rule(key, only),
  check: check(key, only),
  need: needed(key),
});
