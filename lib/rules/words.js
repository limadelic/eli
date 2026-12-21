import { unlisted } from "../flags.js";
import { kinds } from "./local/index.js";

const known = Object.keys(kinds).sort();
const hint = `use ${known.slice(0, -1).join(", ")} or ${known.at(-1)}`;
const [bad, unknown] = unlisted("rules kind", known, hint);

const lacks = (kind) => kind === undefined;
const needs = () => `usage: rules needs a kind, ${hint}`;
const takes = () => "usage: rules takes no files";

const kindmisuse = (kind) => [
  ...[kind].filter(lacks).map(needs),
  ...[kind].filter(bad).map(unknown),
];

export const rulesmisuse = ([, kind, ...files]) => [
  ...kindmisuse(kind),
  ...[files].filter((rest) => rest.length).map(takes),
];

export const printkind = (kind) => {
  kinds[kind].forEach((line) => console.log(line));
  process.exit(0);
};
