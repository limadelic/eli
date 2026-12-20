import { isMap as map, parseDocument as doc } from "yaml";

const parses = (text) => doc(text).errors.length === 0;

const maps = (text) => {
  const top = doc(text).contents;
  return [map(top), top === null].some(Boolean);
};

const checks = [
  [parses, "does not parse"],
  [maps, "is not a map"],
];

export const flaw = (text) => checks.find(([test]) => !test(text));
