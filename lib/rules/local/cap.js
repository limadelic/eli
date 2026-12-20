import { limit } from "../../limit.js";
import { dashes, rules, todo } from "./section.js";

const cap = (name, max, word) => (text) =>
  limit((tree, source) => [dashes(name)(tree, source)])(text, max).map(
    ({ line }) => ({ line, message: `over ${max} ${word}` }),
  );

const todos = cap(todo, 10, "todos");
const ruleset = cap(rules, 50, "rules");

export const rule = "- Todo has 10 rows or fewer. Rules has 50 rows or fewer.";

export const check = (text) => [...todos(text), ...ruleset(text)];
