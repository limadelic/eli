import {
  hit,
  locals,
  riley,
  rules,
  sections,
  single,
  titled,
  todo,
} from "./section.js";

export const choice = '"## Riley", "## Todo" or "## Rules"';

const use = (text) => `${text}, use ${choice}`;

const bodies = (heads) => heads.filter((head) => !titled(heads).includes(head));

const known = [riley, todo, rules];

const first = (heads) =>
  bodies(heads)
    .filter(({ row }) => known.includes(row))
    .at(0);

const locks = (heads) =>
  bodies(heads)
    .filter(({ row }) => [locals, single].includes(row))
    .map(({ line, shown }) => hit(line, use(`"${shown}" is not for a fork`)));

const alien = (heads) =>
  bodies(heads)
    .filter(({ row }) => ![...sections, single].includes(row))
    .map(({ line, shown }) => hit(line, use(`"${shown}" is not a section`)));

const lead = `"${riley}" must be the first section of a fork`;

const firstriley = (heads) =>
  heads.filter(({ row }) => row === riley).slice(0, 1);

const misplaced = (heads) =>
  firstriley(heads)
    .filter((head) => first(heads) !== head)
    .map(({ line }) => hit(line, lead));

const missing = (heads) =>
  [heads.some(({ row }) => row === riley)]
    .filter((has) => !has)
    .map(() => hit(1, `a fork has no "${riley}"`));

export const rule =
  '- A fork starts with "## Riley". ' +
  'Then "## Todo" and "## Rules", in that order.';

const flagged = (heads) => [...locks(heads), ...alien(heads)];

const planned = (heads) => [...missing(heads), ...misplaced(heads)];

export const hits = (heads) => [...flagged(heads), ...planned(heads)];
