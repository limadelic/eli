import { all, tree } from "../../md.js";
import { size } from "../step.chars.js";
import { numbered } from "./numbered.js";
import { listed, ruled } from "./section.js";

const limit = 200;

const items = (text) =>
  all(tree(text)).filter(({ type }) => type === "listItem");

const on =
  (line) =>
  ({ position }) =>
    position.start.line === line;

const long =
  (nodes) =>
  ({ line }) =>
    nodes.filter(on(line)).some((node) => size(node) > limit);

export const rule = "- A row in Todo or Rules has 200 characters or fewer.";

export const check = (text) =>
  listed(numbered(text))
    .filter(({ row }) => ruled(row))
    .filter(long(items(text)))
    .map(({ line }) => ({ line, message: "over 200 characters" }));
