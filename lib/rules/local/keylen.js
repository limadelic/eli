import { keyed } from "./key.js";
import { rulings } from "./ruling.js";

const keyedrow = ({ row }) => keyed.test(row);
const words = ({ row }) => keyed.exec(row)[1].split(" ").length;
const long = (ruling) => words(ruling) > 3;

export const rule = "- A key is 1 to 3 words.";

export const check = (text) =>
  rulings(text)
    .filter(keyedrow)
    .filter(long)
    .map(({ line }) => ({ line, message: "key has more than 3 words" }));
