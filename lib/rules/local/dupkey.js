import { rulings } from "./ruling.js";

const keyed = /^- ([^\s:]+): \S/;

const onlykeyed = ({ row }) => keyed.test(row);
const entry = ({ row, line }) => ({ key: keyed.exec(row)[1], line });
const first =
  (all) =>
  ({ key }, i) =>
    all.findIndex((other) => other.key === key) < i;
const repeat = ({ key, line }) => ({
  line,
  message: `repeats key ${key}`,
});

export const rule =
  "- A key is used one time. " +
  "A new ruling with the same key replaces the old line.";

export const check = (text) => {
  const all = rulings(text).filter(onlykeyed).map(entry);
  return all.filter(first(all)).map(repeat);
};
