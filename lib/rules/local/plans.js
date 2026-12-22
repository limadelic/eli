import { existsSync as exists, statSync as stat } from "node:fs";
import { basename, posix } from "node:path";
import { hit, owned, plans, read, riley, todo } from "./section.js";

const pattern = /\[([a-z]+)\](?!\()/g;
const box = /^- \[x\]/;
const entry = /^- ([a-z]+): (\S+)/;

export const rule =
  "- Each [key] in the riley or todo needs a Plans row, " +
  "and each row's file is under plans/<fork>/.";

const forkof = (file) => basename(file, ".md").replace(/^CLAUDE\.local\./, "");

const named = ({ row, line }) =>
  [entry.exec(row)]
    .filter(Boolean)
    .map(([, key, path]) => ({ key, path: posix.normalize(path), line }));

const planrows = (rows) => owned(plans)(rows).flatMap(named);

const unbox = (row) => row.replace(box, "- ");

const keyed = ({ row, line }) =>
  [...unbox(row).matchAll(pattern)].map(([, key]) => ({ key, line }));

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

const isfile = (path) => [path].filter(exists).some((p) => stat(p).isFile());

const gone = (fork, { key, line, path }) =>
  [path]
    .filter((p) => inside(fork, p))
    .filter((p) => !isfile(p))
    .map(() => hit(line, `${key} has no file ${path}`));

const judge = (fork) => (plan) => [...off(fork, plan), ...gone(fork, plan)];

const scan = (rows, list, fork) => [
  ...marks(list, used(rows)),
  ...list.flatMap(judge(fork)),
];

const hits = (text, fork) => {
  const rows = read(text);
  return scan(rows, planrows(rows), fork);
};

export const check = (text, max, kind, file) =>
  [kind].filter((k) => k === "fork").flatMap(() => hits(text, forkof(file)));
