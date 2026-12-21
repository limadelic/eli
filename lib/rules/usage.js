import { lists } from "./local/index.js";

const kinds = Object.keys(lists).sort();
const hint = `use ${kinds.slice(0, -1).join(", ")} or ${kinds.at(-1)}`;

const lacks = (kind) =>
  [kind]
    .filter((name) => name === undefined)
    .map(() => `usage: rules needs a kind, ${hint}`);

const unknown = (name) => ![undefined, ...kinds].includes(name);

const kindline = (name) =>
  `usage: unknown rules kind ${JSON.stringify(name)}, ${hint}`;

const unlisted = (kind) => [kind].filter(unknown).map(kindline);

const extra = (paths) =>
  [paths]
    .filter((list) => list.length)
    .map(() => "usage: rules takes no files");

export const rulelines = (kind, paths) => [
  ...lacks(kind),
  ...unlisted(kind),
  ...extra(paths),
];
