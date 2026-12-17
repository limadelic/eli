import { hits } from "./ruling.js";

const human = /\bthe human\b/i;

export const check = hits((row) => human.test(row), "names the human");
