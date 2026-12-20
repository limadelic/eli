export const heading = (row) => /^#+( |$)/.test(row);
export const ruled = (row) => /^- /.test(row);

export const locals = "# Locals";
export const riley = "## Riley";
export const todo = "## Todo";
export const rules = "## Rules";

export const sections = [riley, todo, rules, locals];

export const headed = (rows) => rows.filter(({ row }) => heading(row));

const latest = (rows, index) =>
  headed(rows.slice(0, index + 1))
    .map(({ row }) => row)
    .at(-1);

const sectioned = (rows) =>
  rows.map((item, index) => ({ ...item, section: latest(rows, index) }));

export const under = (name) => (rows) =>
  sectioned(rows).filter((item) => item.section === name);

export const within = under(locals);

export const listed = (rows) => [...under(todo)(rows), ...under(rules)(rows)];

export const outside = (rows) =>
  sectioned(rows).filter((item) => item.section !== locals);

const kind = (type) => (node) => node.type === type;
const words = (node) => node.children.map(({ value }) => value).join("");
const label = (node) => `${"#".repeat(node.depth)} ${words(node)}`;
const title = (nodes) => nodes.filter(kind("heading")).map(label).at(-1);
const scoped = (name) => (nodes) =>
  nodes.filter((node, index) => title(nodes.slice(0, index)) === name);
const dashed = (text) => (item) => text[item.position.start.offset] === "-";

export const dashes = (name) => (tree, text) =>
  scoped(name)(tree.children)
    .filter(kind("list"))
    .flatMap((node) => node.children)
    .filter(dashed(text));
