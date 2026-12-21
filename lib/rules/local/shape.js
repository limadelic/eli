import {
  heading,
  hit,
  locals,
  read,
  ruled,
  sections,
  single,
  titled,
} from "./section.js";
import { choice, hits } from "./fork.js";
import { twice } from "./once.js";
import { order } from "./order.js";

const choices = {
  core: '"## Locals", "## Riley", "## Todo" or "## Rules"',
  fork: choice,
};
const quoted = (head) => `"${head.shown}" is not a section`;
const use = (kind, text) => `${text}, use ${choices[kind]}`;
const lone = (head) => head.row === single;
const unnamed = (head) => !sections.includes(head.row);

const reasons = [
  [lone, (head) => `${quoted(head)}, use "## Locals"`],
  [unnamed, (head) => use("core", quoted(head))],
];

const reason = (head) =>
  reasons
    .filter(([test]) => test(head))
    .map(([, text]) => text(head))
    .at(0);

const owner = (heads, { line }) =>
  heads.filter((head) => head.line < line).at(-1);

const bare = (heads, item) =>
  [...titled(heads), undefined].includes(owner(heads, item));

const untitled = (heads) =>
  heads.filter((head) => !titled(heads).includes(head));

const flagged = (heads) =>
  untitled(heads)
    .map((head) => ({ head, text: reason(head) }))
    .filter(({ text }) => text)
    .map(({ head, text }) => hit(head.line, text));

const unknown = (kind, heads) =>
  ({ true: () => flagged(heads), false: () => [] })[kind === "core"]();

const loose = (rows, heads) =>
  rows.filter(({ row }) => ruled(row)).filter((item) => bare(heads, item));

const stray = (kind, rows, heads) =>
  loose(rows, heads)
    .slice(0, 1)
    .map(({ line }) => hit(line, use(kind, "row is under no section")));

const headsof = (rows) => rows.filter(({ row }) => heading(row));

const names = {
  core: sections,
  fork: sections.filter((row) => row !== locals),
};

const orders = (kind, rows) => [
  ...order(kind, headsof(rows)),
  ...twice(headsof(rows), names[kind]),
];

const found = (kind, rows) => [
  ...unknown(kind, headsof(rows)),
  ...orders(kind, rows),
  ...stray(kind, rows, headsof(rows)),
];

const forks = (kind, rows) =>
  ({ true: () => hits(headsof(rows)), false: () => [] })[kind === "fork"]();

export const rule =
  '- A core starts with "## Locals" when it has forks. ' +
  'Then "## Riley", "## Todo" and "## Rules", in that order.';

export const check = (text, max, kind) => {
  const rows = read(text);
  return [...found(kind, rows), ...forks(kind, rows)];
};
