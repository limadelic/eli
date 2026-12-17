import { numbered } from "./numbered.js";
import { outside } from "./section.js";

const heading = (row) => /^#+ /.test(row);
const ruling = (row) => /^- /.test(row);

const start = (rows) =>
  [rows.findIndex(({ row }) => heading(row)), rows.length].find((i) => i >= 0);

export const rulings = (text) => {
  const rows = outside(numbered(text));
  return rows.slice(start(rows) + 1).filter(({ row }) => ruling(row));
};

export const hits = (test, message) => (text) =>
  rulings(text)
    .filter(({ row }) => test(row))
    .map(({ line }) => ({ line, message }));
