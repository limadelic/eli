import { when } from "./when.js";

const added = (list) =>
  list
    .filter((row) => row[0] !== "-")
    .reduce((sum, row) => sum + Number(row[0]), 0);

const wipcut = (list) => [
  ...when(list.length > 100, `${list.length} files`),
  ...when(added(list) > 5000, `${added(list)} lines`),
];

const nodone = (names, size) =>
  when(!names.includes("done"), `pr/size wip has ${size} and no done`);

const wipsize = (names, rows) =>
  names
    .filter((name) => name === "wip")
    .flatMap(() => wipcut(rows("wip")))
    .flatMap((size) => nodone(names, size));

const cap = (size, max, what) =>
  when(size > max, `pr/size done has ${size} ${what}, max is ${max}`);

const donecut = (list) => [
  ...cap(list.length, 100, "files"),
  ...cap(added(list), 5000, "lines"),
];

const min = "min is over 50 files or over 2000 lines";

const passes = (list) => [list.length > 50, added(list) > 2000].includes(true);

const under = (list) =>
  when(
    !passes(list),
    `pr/size done has ${list.length} files and ${added(list)} lines, ${min}`,
  );

const nodiff = (list) => list.length === 0;

const donemin = (list) => ({ true: [], false: under(list) })[nodiff(list)];

const doneall = (list) => [...donecut(list), ...donemin(list)];

const donesize = (names, rows) =>
  names.filter((name) => name === "done").flatMap(() => doneall(rows("done")));

export const sizes = (names, rows) => [
  ...wipsize(names, rows),
  ...donesize(names, rows),
];
