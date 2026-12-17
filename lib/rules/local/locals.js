import { numbered } from "./numbered.js";
import { within } from "./section.js";

const absolute = (path) => /^\/.*\.md$/.test(path);
const value = (row) => row.slice(row.lastIndexOf(": ") + 2);

const rules = [
  [(row) => !row.includes(": "), 'row must be "- <fork name>: <abs path>"'],
  [(row) => !absolute(value(row)), "row is not a path"],
];

const message = (row) =>
  rules
    .filter(([test]) => test(row))
    .map(([, text]) => text)
    .at(0);

const local = (row) => /^- /.test(row);

export const rule =
  '- Each "# Locals" row is "- <fork name>: <absolute path to an .md>".';

export const check = (text) =>
  within(numbered(text))
    .filter(({ row }) => local(row))
    .map(({ row, line }) => ({ line, message: message(row) }))
    .filter((hit) => hit.message);
