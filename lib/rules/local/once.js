import { hit, leader, sections } from "./section.js";

export const rule = "- Each section is used one time.";

const repeats = (heads) =>
  heads
    .filter(({ row }) => sections.includes(row))
    .filter((head) => leader(heads, head) !== head);

const message = (heads, head) =>
  `"${head.shown}" is already at line ${leader(heads, head).line}`;

export const twice = (heads) =>
  repeats(heads).map((head) => hit(head.line, message(heads, head)));
