import { hits } from "./ruling.js";

const unkeyed = (row) => /^- (?![^\s:]+: \S)/.test(row);

export const rule = '- Each ruling is one line: "- <key>: <clean words>".';

export const check = hits(unkeyed, 'must be "- <key>: <words>"');
