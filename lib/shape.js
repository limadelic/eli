import { parse, parseDocument as doc } from "yaml";

const parses = (text) => doc(text).errors.length === 0;

const maps = (text) => Object(parse(text)).constructor === Object;

const checks = [
  [parses, "does not parse"],
  [maps, "is not a map"],
];

export const flaw = (text) => checks.find(([test]) => !test(text));
