import { all, tree } from "../../md.js";
import { size } from "../step.chars.js";
import { read, ruled, within } from "./section.js";

const items = (text) =>
  all(tree(text)).filter(({ type }) => type === "listItem");

const on =
  (line) =>
  ({ position }) =>
    position.start.line === line;

const long =
  (nodes, limit) =>
  ({ line }) =>
    nodes.filter(on(line)).some((node) => size(node) > limit.max);

export const rule = (limit) =>
  `- A row in Todo or Rules has ${limit.max} characters or fewer.`;

const hit =
  (limit) =>
  ({ line }) => ({ line, message: `over ${limit.max} characters` });

const kept =
  (limit) =>
  ({ row, owner }) =>
    [ruled(row), within(limit, owner)].every(Boolean);

export const check = (text, limit) =>
  read(text)
    .filter(kept(limit))
    .filter(long(items(text), limit))
    .map(hit(limit));
