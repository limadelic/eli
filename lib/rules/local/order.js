import { hit, leader, localshead, sections } from "./section.js";

const ordered = { core: sections, fork: sections.slice(2) };
const rank = (row) => sections.indexOf(row);
const unique = (heads) => heads.filter((head) => leader(heads, head) === head);

const sooner = (heads, head) =>
  heads
    .slice(0, heads.indexOf(head))
    .filter((prev) => rank(prev.row) > rank(head.row));

const pairs = (kind, heads) =>
  heads
    .filter(({ row }) => ordered[kind].includes(row))
    .map((head) => ({ head, prev: sooner(heads, head).at(0) }))
    .filter(({ prev }) => prev);

const firsts = (kind, heads) =>
  pairs(kind, heads).filter(({ head }) => head.row === localshead);

const befores = (kind, heads) =>
  pairs(kind, heads).filter(({ head }) => head.row !== localshead);

const late = ({ head }) =>
  hit(head.line, `"${head.shown}" must be the first section`);

const early = ({ head, prev }) =>
  hit(head.line, `"${head.shown}" must be before "${prev.shown}"`);

export const order = (kind, heads) => {
  const kept = unique(heads);
  return [...firsts(kind, kept).map(late), ...befores(kind, kept).map(early)];
};
