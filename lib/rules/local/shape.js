import { read, heading, locals, ruled, sections } from "./section.js";

const single = "# Locals";
const named = {
  core: sections,
  fork: sections.filter((row) => row !== locals),
};
const choices = {
  core: '"## Locals", "## Riley", "## Todo" or "## Rules"',
  fork: '"## Riley", "## Todo" or "## Rules"',
};
const rank = (row) => sections.indexOf(row);
const hit = (line, message) => ({ line, message });
const quoted = (head) => `"${head.shown}" is not a section`;
const use = (kind, text) => `${text}, use ${choices[kind]}`;
const lone = (head) => head.row === single;
const unnamed = (kind) => (head) => !named[kind].includes(head.row);

const reasons = {
  core: [
    [lone, (head) => `${quoted(head)}, use "## Locals"`],
    [unnamed("core"), (head) => use("core", quoted(head))],
  ],
  fork: [[unnamed("fork"), (head) => use("fork", quoted(head))]],
};

const reason = (kind, head) =>
  reasons[kind]
    .filter(([test]) => test(head))
    .map(([, text]) => text(head))
    .at(0);

const titled = (heads) =>
  heads
    .slice(0, 1)
    .filter(({ row }) => /^# /.test(row))
    .filter(({ row }) => row !== single);

const owner = (heads, { line }) =>
  heads.filter((head) => head.line < line).at(-1);

const bare = (heads, item) =>
  [...titled(heads), undefined].includes(owner(heads, item));

const unknown = (kind, heads) =>
  heads
    .filter((head) => !titled(heads).includes(head))
    .filter((head) => reason(kind, head))
    .map((head) => hit(head.line, reason(kind, head)));

const sooner = (heads, head) =>
  heads
    .slice(0, heads.indexOf(head))
    .filter((prev) => rank(prev.row) > rank(head.row));

const pairs = (kind, heads) =>
  heads
    .filter(({ row }) => named[kind].includes(row))
    .map((head) => ({ head, prev: sooner(heads, head).at(0) }))
    .filter(({ prev }) => prev);

const firsts = (kind, heads) =>
  pairs(kind, heads).filter(({ head }) => head.row === locals);

const befores = (kind, heads) =>
  pairs(kind, heads).filter(({ head }) => head.row !== locals);

const late = ({ head }) =>
  hit(head.line, `"${head.shown}" must be the first section`);

const early = ({ head, prev }) =>
  hit(head.line, `"${head.shown}" must be before "${prev.shown}"`);

const order = (kind, heads) => [
  ...firsts(kind, heads).map(late),
  ...befores(kind, heads).map(early),
];

const loose = (rows, heads) =>
  rows.filter(({ row }) => ruled(row)).filter((item) => bare(heads, item));

const stray = (kind, rows, heads) =>
  loose(rows, heads)
    .slice(0, 1)
    .map(({ line }) => hit(line, use(kind, "row is under no section")));

const headsof = (rows) => rows.filter(({ row }) => heading(row));

const found = (kind, rows) => [
  ...unknown(kind, headsof(rows)),
  ...order(kind, headsof(rows)),
  ...stray(kind, rows, headsof(rows)),
];

export const rule =
  '- A core starts with "## Locals" when it has forks. ' +
  'Then "## Riley", "## Todo" and "## Rules", in that order.';

export const check = (text, max, kind) => found(kind, read(text));
