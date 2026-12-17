import { hits } from "./ruling.js";

const unkeyed = (row) => /^- (?![a-z0-9]+( [a-z0-9]+)*: \S)/.test(row);

export const rule = '- Each ruling is one line: "- <key>: <clean words>".';

export const check = hits(unkeyed, 'must be "- <key>: <words>"');
