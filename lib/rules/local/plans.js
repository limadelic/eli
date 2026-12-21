import { existsSync as exists } from "node:fs";
import { basename } from "node:path";
import { hit, owned, plans, read, riley, todo } from "./section.js";

const pattern = /\[([a-z]+)\]/g;
const entry = /^- ([a-z]+): (\S+)/;

export const rule =
  "- Each [key] in the riley or todo needs a Plans row, " +
  "and each row's file is under plans/<fork>/.";

const forkof = (file) => basename(file, ".md").split(".").at(-1);

const named = ({ row, line }) =>
  [entry.exec(row)]
    .filter(Boolean)
    .map(([, key, path]) => ({ key, path, line }));

const planrows = (rows) => owned(plans)(rows).flatMap(named);

const keyed = ({ row, line }) =>
  [...row.matchAll(pattern)].map(([, key]) => ({ key, line }));

const known = (list, key) => list.some((plan) => plan.key === key);

const used = (rows) =>
  [...owned(riley)(rows), ...owned(todo)(rows)].flatMap(keyed);

const marks = (list, marked) =>
  marked
    .filter(({ key }) => !known(list, key))
    .map(({ key, line }) => hit(line, `[${key}] has no plan`));

const inside = (fork, path) => path.startsWith(`plans/${fork}/`);

const off = (fork, { key, line, path }) =>
  [path]
    .filter((p) => !inside(fork, p))
    .map(() => hit(line, `${key} is not in plans/${fork}/`));

const gone = (fork, { key, line, path }) =>
  [path]
    .filter((p) => inside(fork, p))
    .filter((p) => !exists(p))
    .map(() => hit(line, `${key} has no file ${path}`));

const judge = (fork, keys) => (plan) => [
  ...off(fork, plan),
  ...gone(fork, plan).filter(() => keys.includes(plan.key)),
];

const scan = (rows, list, fork) => {
  const marked = used(rows);
  const keys = marked.map(({ key }) => key);
  return [...marks(list, marked), ...list.flatMap(judge(fork, keys))];
};

const hits = (text, fork) => {
  const rows = read(text);
  return scan(rows, planrows(rows), fork);
};

export const check = (text, max, kind, file) =>
  [kind].filter((k) => k === "fork").flatMap(() => hits(text, forkof(file)));
