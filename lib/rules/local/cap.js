import { numbered } from "./numbered.js";
import { rules, ruled, todo, under } from "./section.js";

const cap = (section, limit, label) => (text) =>
  under(section)(numbered(text))
    .filter(({ row }) => ruled(row))
    .slice(limit, limit + 1)
    .map(({ line }) => ({ line, message: `over ${limit} ${label}` }));

const todos = cap(todo, 10, "todos");
const ruleset = cap(rules, 50, "rules");

export const rule = "- Todo has 10 rows or fewer. Rules has 50 rows or fewer.";

export const check = (text) => [...todos(text), ...ruleset(text)];
