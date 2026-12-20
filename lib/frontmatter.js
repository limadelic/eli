import {
  isAlias as alias,
  isScalar as scalar,
  parseDocument as parse,
  visit,
} from "yaml";
import { kind, rule } from "./name.js";
import { items } from "./skills.js";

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

const hop = (tree) => (node) =>
  [...[node].filter(alias).map((x) => x.resolve(tree)), node].find(Boolean);

const values = (node) =>
  String([node, ...items(node)].filter(scalar).map((hit) => hit.value));

const value = (tree, id) => values(hop(tree)(tree.get(id, true))).trim();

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

const naming = (text, file, parsed) =>
  [value(parsed, "name")]
    .filter(given)
    .flatMap((raw) => notes(raw, file, line(text, "name")));

const sized =
  (text, parsed) =>
  ({ id, max }) =>
    hits(text, id, max, value(parsed, id));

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
