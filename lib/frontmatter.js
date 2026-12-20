import { parseDocument as parse, visit } from "yaml";
import { kind, rule } from "./name.js";

const head = /^---\n([\s\S]*?)\n---(?=\n|$)/g;

const fields = (file, row) => [
  { id: "name", max: row.name[kind(file)] },
  { id: "description", max: row.frontmatter.description },
];

const size = (raw) => [...raw].length;

const bodies = (text) => [...text.matchAll(head)].map(([, body]) => body);

const doc = (text) => parse(bodies(text).join(""));

const aliases = (parsed) => {
  const found = [];
  visit(parsed, { Alias: (key, node) => void found.push(node) });
  return found;
};

const dangling = (parsed) =>
  aliases(parsed).filter((node) => !node.resolve(parsed));

const broken = (parsed) => [...parsed.errors, ...dangling(parsed)].length > 0;

const sound = (parsed) => !broken(parsed);

const read = (parsed) =>
  [parsed].filter(sound).map((item) => Object.assign({}, item.toJS()));

const nullish = (raw) => ![undefined, null].includes(raw);

const value = (data, id) => String([data[id], ""].find(nullish)).trim();

const at = (text, id) => Math.max(0, text.search(new RegExp(`^${id}:`, "m")));

const line = (text, id) => text.slice(0, at(text, id)).split("\n").length;

const error = (id, line) => ({ line, id });

const missing = (id) => ({ ...error(id, 1), actual: "missing" });

const long = (text, id, max, raw) => ({
  ...error(id, line(text, id)),
  actual: size(raw),
  max,
});

const absent = (raw) => raw === "";

const over = (max) => (raw) => size(raw) > max;

const hits = (text, id, max, raw) => [
  ...[raw].filter(absent).map(() => missing(id)),
  ...[raw].filter(over(max)).map(() => long(text, id, max, raw)),
];

const unparsed = { id: "frontmatter", line: 1, message: "does not parse" };

const syntax = (parsed) => [parsed].filter(broken).map(() => unparsed);

const given = (raw) => raw !== "";

const notes = (raw, file, at) =>
  rule(file)
    .checks.flatMap((check) => check(raw, file))
    .map((message) => ({ ...error("name", at), message }));

const naming = (text, file, data) =>
  [value(data, "name")]
    .filter(given)
    .flatMap((raw) => notes(raw, file, line(text, "name")));

const sized =
  (text, data) =>
  ({ id, max }) =>
    hits(text, id, max, value(data, id));

const checks = (text, file, row) => (data) => [
  ...fields(file, row).flatMap(sized(text, data)),
  ...naming(text, file, data),
];

export const frontmatter = (text, file, row) => {
  const parsed = doc(text);
  return [...syntax(parsed), ...read(parsed).flatMap(checks(text, file, row))];
};

export const blank = (text) =>
  text.replace(head, (block) => block.replace(/[^\n]/g, ""));
