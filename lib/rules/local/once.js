import { hit, leader } from "./section.js";

export const rule = "- Each section is used one time.";

const repeats = (heads, known) =>
  heads
    .filter(({ row }) => known.includes(row))
    .filter((head) => leader(heads, head) !== head);

const message = (heads, head) =>
  `"${head.shown}" is already at line ${leader(heads, head).line}`;

export const twice = (heads, known) =>
  repeats(heads, known).map((head) => hit(head.line, message(heads, head)));
