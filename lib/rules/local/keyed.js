import { hits } from "./ruling.js";

const unkeyed = (row) => /^- (?![^\s:]+: \S)/.test(row);

export const check = hits(unkeyed, 'must be "- <key>: <words>"');
