import { numbered } from "./numbered.js";
import { under } from "./section.js";
import { rulings } from "./ruling.js";
import { keyed } from "./key.js";

const unkeyed = (row) => !keyed.test(row);
const quote = (row) => /^- ".+"$/.test(row);
const message = 'must be "- <key>: <words>"';

const riley = (text) =>
  under("## Riley")(numbered(text))
    .filter(({ row }) => quote(row))
    .map(({ line }) => line);

export const rule = '- Each ruling is one line: "- <key>: <clean words>".';

export const check = (text) =>
  rulings(text)
    .filter(({ row }) => unkeyed(row))
    .filter(({ line }) => !riley(text).includes(line))
    .map(({ line }) => ({ line, message }));
