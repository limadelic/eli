import { limit } from "../../limit.js";
import { rules, todo } from "./section.js";

const heading = (node) => node.type === "heading";
const list = (node) => node.type === "list";
const words = (node) => node.children.map(({ value }) => value).join("");
const label = (node) => `${"#".repeat(node.depth)} ${words(node)}`;

const latest = (nodes) => nodes.filter(heading).map(label).at(-1);

const sectioned = (nodes) =>
  nodes.map((node, index) => ({
    node,
    section: latest(nodes.slice(0, index)),
  }));

const under = (name) => (nodes) =>
  sectioned(nodes)
    .filter(({ section }) => section === name)
    .map(({ node }) => node);

const dashed = (text) => (item) => text[item.position.start.offset] === "-";

const items = (name) => (tree, text) =>
  under(name)(tree.children)
    .filter(list)
    .flatMap((node) => node.children)
    .filter(dashed(text));

const cap = (name, max, word) => (text) =>
  limit((tree, source) => [items(name)(tree, source)])(text, max).map(
    ({ line }) => ({ line, message: `over ${max} ${word}` }),
  );

const todos = cap(todo, 10, "todos");
const ruleset = cap(rules, 50, "rules");

export const rule = "- Todo has 10 rows or fewer. Rules has 50 rows or fewer.";

export const check = (text) => [...todos(text), ...ruleset(text)];
