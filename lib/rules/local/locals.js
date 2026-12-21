import { localshead, owned, read, ruled } from "./section.js";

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

export const rule =
  '- Each "## Locals" row is "- <fork name>: <absolute path to an .md>".';

const ruledin = (text) =>
  owned(localshead)(read(text)).filter(({ row }) => ruled(row));

const hitof = ({ row, line }) => ({ line, message: message(row) });

export const check = (text) =>
  ruledin(text)
    .map(hitof)
    .filter((hit) => hit.message);
