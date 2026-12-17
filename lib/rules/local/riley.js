import { numbered } from "./numbered.js";

const riley = (row) => row === "## Riley";
const heading = (row) => /^#+ /.test(row);

const after = (rows, index) =>
  rows.slice(index + 1).some(({ row }) => heading(row));

const mark = (rows) => rows.findIndex(({ row }) => riley(row));

const hit = (rows, index) =>
  rows
    .slice(index, index + 1)
    .filter(() => after(rows, index))
    .map(({ line }) => ({ line, message: "riley is not the last section" }));

export const rule = "- The Riley section is the last section.";

export const check = (text) => {
  const rows = numbered(text);
  return hit(rows, mark(rows));
};
