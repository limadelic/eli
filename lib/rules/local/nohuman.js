import { hits } from "./ruling.js";

const human = /\bthe human\b/i;

export const rule = '- A ruling does not say "the human".';

export const check = hits((row) => human.test(row), "names the human");
