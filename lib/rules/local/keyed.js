import { numbered } from "./numbered.js";
import { riley, under } from "./section.js";
import { rulings } from "./ruling.js";
import { keyed } from "./key.js";

const unkeyed = (row) => !keyed.test(row);
const quote = (row) => /^- ".+"$/.test(row);
const message = 'must be "- <key>: <words>"';

const quotes = (text) =>
  under(riley)(numbered(text))
    .filter(({ row }) => quote(row))
    .map(({ line }) => line);

export const rule = '- Each ruling is one line: "- <key>: <clean words>".';

const unquoted = (text) => {
  const quoted = new Set(quotes(text));
  return ({ line }) => !quoted.has(line);
};

export const check = (text) =>
  rulings(text)
    .filter(({ row }) => unkeyed(row))
    .filter(unquoted(text))
    .map(({ line }) => ({ line, message }));
