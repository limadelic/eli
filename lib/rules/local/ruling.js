import { outside, read, ruled } from "./section.js";

export const rulings = (text) =>
  outside(read(text)).filter(({ row }) => ruled(row));

export const hits = (test, message) => (text) =>
  rulings(text)
    .filter(({ row }) => test(row))
    .map(({ line }) => ({ line, message }));
