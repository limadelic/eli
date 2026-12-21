import { keyed } from "./key.js";
import { allrulings } from "./ruling.js";

const onlykeyed = ({ row }) => keyed.test(row);
const entry = ({ row, line, owner }) => {
  const key = keyed.exec(row)[1];
  return { key, id: `${owner}\n${key}`, line };
};
const first =
  (all) =>
  ({ id }, i) =>
    all.findIndex((other) => other.id === id) < i;
const repeat = ({ key, line }) => ({
  line,
  message: `repeats key ${key}`,
});

export const rule =
  "- A key is used one time in its section. " +
  "A new ruling with the same key replaces the old line.";

export const check = (text) => {
  const all = allrulings(text).filter(onlykeyed).map(entry);
  return all.filter(first(all)).map(repeat);
};
