import { all, tree } from "../../md.js";
import { heading } from "./section.js";

const trim = (row) => [row, row.replace(/[ \t]+$/, "")][Number(heading(row))];

const spaced = (row) => row.replace(/[\u2028\u2029\r]/g, " ");

const lone = (text) => text.replace(/\r(?!\n)/g, " ");

const coded = (node) => node.type === "code";

const span = ({ position: { start, end } }) =>
  Array.from(
    { length: end.line - start.line + 1 },
    (skip, index) => start.line + index,
  );

const number = (text) =>
  text
    .split(/\r?\n/)
    .map((row, index) => ({ row: trim(spaced(row)), line: index + 1 }));

const codes = (text) =>
  all(tree(lone(text)))
    .filter(coded)
    .flatMap(span);

export const numbered = (text) => {
  const code = new Set(codes(text));
  return number(text).filter(({ line }) => !code.has(line));
};
