import { numbered } from "./numbered.js";
import { headed, locals, sections } from "./section.js";

const choices = '"## Riley", "## Todo" or "## Rules"';
const named = (row) => sections.includes(row);
const rank = (row) => sections.indexOf(row);
const ruled = (row) => /^- /.test(row);
const hit = (line, message) => ({ line, message });
const use = (text) => `${text}, use ${choices}`;

const titled = (heads) =>
  heads
    .slice(0, 1)
    .filter(({ row }) => /^# /.test(row))
    .filter(({ row }) => row !== locals);

const owner = (heads, { line }) =>
  heads.filter((head) => head.line < line).at(-1);

const bare = (heads, item) =>
  [...titled(heads), undefined].includes(owner(heads, item));

const unknown = (heads) =>
  heads
    .filter((head) => !named(head.row))
    .filter((head) => !titled(heads).includes(head))
    .map(({ row, line }) => hit(line, use(`"${row}" is not a section`)));

const sooner = (heads, head) =>
  heads
    .slice(0, heads.indexOf(head))
    .filter((prev) => rank(prev.row) > rank(head.row));

const pairs = (heads) =>
  heads
    .filter(({ row }) => named(row))
    .map((head) => ({ head, prev: sooner(heads, head).at(0) }))
    .filter(({ prev }) => prev);

const order = (heads) =>
  pairs(heads).map(({ head, prev }) =>
    hit(head.line, `"${head.row}" must be before "${prev.row}"`),
  );

const loose = (rows, heads) =>
  rows.filter(({ row }) => ruled(row)).filter((item) => bare(heads, item));

const stray = (rows, heads) =>
  loose(rows, heads)
    .slice(0, 1)
    .map(({ line }) => hit(line, use("row is under no section")));

export const rule =
  '- The sections are "## Riley", "## Todo" and "## Rules", in that order. ' +
  '"# Locals" can be the last section.';

export const check = (text) => {
  const rows = numbered(text);
  const heads = headed(rows);
  return [...unknown(heads), ...order(heads), ...stray(rows, heads)];
};
