import { outside, read, ruled } from "./section.js";

const ruledrows = (rows) => rows.filter(({ row }) => ruled(row));

export const rulings = (text) => ruledrows(outside(read(text)));

export const allrulings = (text) => ruledrows(read(text));

export const hits = (test, message) => (text) =>
  rulings(text)
    .filter(({ row }) => test(row))
    .map(({ line }) => ({ line, message }));
