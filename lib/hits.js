import { readFileSync as slurp } from "node:fs";

const detail = ({ actual, max }) =>
  [actual, max].filter((part) => part !== undefined).join(" > ");

const byfile = (a, b) => a.path.localeCompare(b.path);
const byline = (a, b) => a.line - b.line;
const byid = (a, b) => a.id.localeCompare(b.id);
const order = (a, b) =>
  [byfile(a, b), byline(a, b), byid(a, b), 0].find((diff) => diff !== 0);

const tag = (file) => (hit) => ({ ...hit, path: file });

const head = (hit) => `${hit.path}:${hit.line} ${hit.id}`;

const text = (hit) => [hit.message, detail(hit)].find(Boolean);

export const sorted = (hits) => hits.toSorted(order);

export const lint = (table, kind, file, shown) =>
  table[kind](slurp(file, "utf8"), shown).map(tag(shown));

export const show = (hits) =>
  hits.forEach((hit) => console.log(head(hit), text(hit)));
