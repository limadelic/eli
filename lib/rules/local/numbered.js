import { heading } from "./section.js";

const trim = (row) => [row, row.replace(/[ \t]+$/, "")][Number(heading(row))];

const spaced = (row) => row.replace(/[\u2028\u2029]/g, " ");

const clean = (part) => trim(spaced(part.replace(/\r?\n?$/, "")));

const sum = (parts) => parts.reduce((total, part) => total + part.length, 0);

const entry = (parts, part, index) => ({
  row: clean(part),
  line: index + 1,
  offset: sum(parts.slice(0, index)),
});

export const number = (text) => {
  const parts = text.split(/(?<=\r\n|\r(?!\n)|\n)/);
  return parts.map((part, index) => entry(parts, part, index));
};
