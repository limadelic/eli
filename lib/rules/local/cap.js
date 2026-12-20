import { owned, read, rules, todo } from "./section.js";

const bullet = (row) => /^-( |$)/.test(row);

const under = (name) => (text) =>
  owned(name)(read(text)).filter(({ row }) => bullet(row));

const cap = (name, max, word) => (text) =>
  under(name)(text)
    .slice(max, max + 1)
    .map(({ line }) => ({ line, message: `over ${max} ${word}` }));

const todos = cap(todo, 10, "todos");
const ruleset = cap(rules, 50, "rules");

export const rule = "- Todo has 10 rows or fewer. Rules has 50 rows or fewer.";

export const check = (text) => [...todos(text), ...ruleset(text)];
