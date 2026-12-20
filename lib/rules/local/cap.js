import { owned, read, ruled, rules, todo } from "./section.js";

const under = (name) => (text) =>
  owned(name)(read(text)).filter(({ row }) => ruled(row));

const cap = (name, max, word) => (text) =>
  under(name)(text)
    .slice(max, max + 1)
    .map(({ line }) => ({ line, message: `over ${max} ${word}` }));

export const rule = (limit) =>
  `- Todo has ${limit.todo} rows or fewer. ` +
  `Rules has ${limit.rules} rows or fewer.`;

export const check = (text, limit) => [
  ...cap(todo, limit.todo, "todos")(text),
  ...cap(rules, limit.rules, "rules")(text),
];
