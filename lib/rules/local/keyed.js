import { hits } from "./ruling.js";
import { keyed } from "./key.js";

const unkeyed = (row) => !keyed.test(row);

export const rule = '- Each ruling is one line: "- <key>: <clean words>".';

export const check = hits(unkeyed, 'must be "- <key>: <words>"');
