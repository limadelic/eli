import { heading } from "./section.js";

const opener = (row) => row.replace(/^ {0,3}(`{3,}|~{3,}).*|.*/, "$1");

const closer = (marker, row) =>
  new RegExp(`^ {0,3}${marker[0]}{${marker.length},} *$`).test(row);

const opening = (marker, row) => opener(row);

const closing = (marker, row) => [marker, ""][Number(closer(marker, row))];

const next = (marker, row) =>
  [opening, closing][Number(marker !== "")](marker, row);

const walk = (state, { row }) => {
  const marker = next(state.marker, row);
  return { marker, flags: [...state.flags, state.marker + marker !== ""] };
};

const trim = (row) => [row, row.replace(/[ \t]+$/, "")][Number(heading(row))];

const spaced = (row) => row.replace(/[\u2028\u2029\r]/g, " ");

const number = (text) =>
  text
    .split(/\r?\n/)
    .map((row, index) => ({ row: trim(spaced(row)), line: index + 1 }));

export const numbered = (text) => {
  const rows = number(text);
  const { flags } = rows.reduce(walk, { marker: "", flags: [] });
  return rows.filter((item, index) => !flags[index]);
};
