import { tree } from "../../md.js";

export const heading = (row) => /^#+( |$)/.test(row);
export const ruled = (row) => /^-( |$)/.test(row);

export const localshead = "## Locals";
export const plans = "## Plans";
export const riley = "## Riley";
export const todo = "## Todo";
export const rules = "## Rules";

export const sections = [localshead, riley, todo, rules];

export const single = "# Locals";

export const hit = (line, message) => ({ line, message });

export const leader = (heads, head) =>
  heads.find(({ row }) => row === head.row);

export const titled = (heads) =>
  heads
    .slice(0, 1)
    .filter(({ row }) => /^# /.test(row))
    .filter(({ row }) => row !== single);

export const untitled = (heads) => {
  const titles = titled(heads);
  return heads.filter((head) => !titles.includes(head));
};

export const slot = { [todo]: "todo", [rules]: "rules" };

export const within = (limit, owner) => limit.in.includes(slot[owner]);

const kind = (type) => (node) => node.type === type;
const words = (node) => node.children.map(({ value }) => value).join("");
const label = (node) => `${"#".repeat(node.depth)} ${words(node)}`.trimEnd();
const title = (nodes) => nodes.filter(kind("heading")).map(label).at(-1);
const at = (node) => node.position.start.line;
const lines = /\r\n|\r|\n/;
const spaced = (line) => line.replace(/[\u2028\u2029]/g, " ");
const marked = (line) => spaced(line).replace(/^-\t/, "- ");

const raw = (text, { position: { start, end } }) =>
  text.slice(start.offset, end.offset).split(lines)[0];
const first = (text, node) => marked(raw(text, node));
const shown = (text, node) => spaced(raw(text, node)).trimEnd();

const owners = (nodes) =>
  nodes.map((node, index) => ({ node, owner: title(nodes.slice(0, index)) }));

const entry = (text, owner) => (item) => ({
  row: first(text, item),
  line: at(item),
  owner,
});

const items = (text, { node, owner }) => node.children.map(entry(text, owner));

const lists = (text, nodes) =>
  owners(nodes)
    .filter(({ node }) => kind("list")(node))
    .flatMap((group) => items(text, group));

const headed = (text) => (node) => ({
  row: label(node),
  shown: shown(text, node),
  line: at(node),
});

const heads = (text, nodes) => nodes.filter(kind("heading")).map(headed(text));

const byline = (a, b) => a.line - b.line;

const parts = (text) => {
  const nodes = tree(text).children;
  return [...heads(text, nodes), ...lists(text, nodes)];
};

export const read = (text) => parts(text).toSorted(byline);

export const owned = (name) => (rows) =>
  rows.filter(({ owner }) => owner === name);

export const outside = (rows) =>
  rows.filter(({ owner }) => owner !== localshead);

export const listed = (rows) => [...owned(todo)(rows), ...owned(rules)(rows)];
