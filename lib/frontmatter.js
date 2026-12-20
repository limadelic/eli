import { parseDocument as parse } from "yaml";
import { kind, rule } from "./name.js";
import { broken, nested, sound, value } from "./nodes.js";

const head = /^---\n([\s\S]*?)\n---(?=\n|$)/g;

const open = "---\n".length;

const fields = (file, row) => [
  { id: "name", max: row.name[kind(file)] },
  { id: "description", max: row.frontmatter.description },
];

const size = (raw) => [...raw].length;

const bodies = (text) => [...text.matchAll(head)].map(([, body]) => body);

const doc = (text) => parse(bodies(text).join(""));

const start = (parsed, id) =>
  parsed.contents.items.find((pair) => pair.key.value === id).key.range[0];

const line = (text, parsed, id) =>
  text.slice(0, start(parsed, id) + open).split("\n").length;

const error = (id, line) => ({ line, id });

const missing = (id) => ({ ...error(id, 1), actual: "missing" });

const long = (text, parsed, id, max, raw) => ({
  ...error(id, line(text, parsed, id)),
  actual: size(raw),
  max,
});

const wrong = (text, parsed, id) => ({
  ...error(id, line(text, parsed, id)),
  message: "is not a string",
});

const absent = (raw) => raw === "";

const over = (max) => (raw) => size(raw) > max;

const hits = (text, parsed, id, max, raw) => [
  ...[raw].filter(absent).map(() => missing(id)),
  ...[raw].filter(over(max)).map(() => long(text, parsed, id, max, raw)),
];

const unparsed = { id: "frontmatter", line: 1, message: "does not parse" };

const syntax = (parsed) => [parsed].filter(broken).map(() => unparsed);

const given = (parsed) => (raw) =>
  [raw !== "", !nested(parsed, "name")].every(Boolean);

const notes = (raw, file, at) =>
  rule(file)
    .checks.flatMap((check) => check(raw, file))
    .map((message) => ({ ...error("name", at), message }));

const naming = (text, file, parsed) =>
  [value(parsed, "name")]
    .filter(given(parsed))
    .flatMap((raw) => notes(raw, file, line(text, parsed, "name")));

const verdict = {
  true: (text, parsed, id) => [wrong(text, parsed, id)],
  false: (text, parsed, id, max, raw) => hits(text, parsed, id, max, raw),
};

const sized =
  (text, parsed) =>
  ({ id, max }) =>
    verdict[nested(parsed, id)](text, parsed, id, max, value(parsed, id));

const checks = (text, file, row) => (parsed) => [
  ...fields(file, row).flatMap(sized(text, parsed)),
  ...naming(text, file, parsed),
];

export const frontmatter = (text, file, row) => {
  const parsed = doc(text);
  const rest = [parsed].filter(sound).flatMap(checks(text, file, row));
  return [...syntax(parsed), ...rest];
};

export const blank = (text) =>
  text.replace(head, (block) => block.replace(/[^\n]/g, ""));
