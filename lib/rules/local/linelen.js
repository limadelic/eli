import { all, tree } from "../../md.js";
import { size } from "../step.chars.js";
import { listed, pick, read, ruled } from "./section.js";

const items = (text) =>
  all(tree(text)).filter(({ type }) => type === "listItem");

const on =
  (line) =>
  ({ position }) =>
    position.start.line === line;

const long =
  (nodes, limit) =>
  ({ line, owner }) =>
    nodes.filter(on(line)).some((node) => size(node) > pick(limit, owner));

export const rule = (limit) =>
  `- A row in Todo or Rules has ${limit.todo} characters or fewer.`;

const hit =
  (limit) =>
  ({ line, owner }) => ({
    line,
    message: `over ${pick(limit, owner)} characters`,
  });

export const check = (text, limit) =>
  listed(read(text))
    .filter(({ row }) => ruled(row))
    .filter(long(items(text), limit))
    .map(hit(limit));
