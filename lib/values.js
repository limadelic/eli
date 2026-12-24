const marks = ["-", "*", "+"];

const number = (value) => typeof value === "number";

const marker = (value) => marks.includes(value);

const named = (name) => typeof name === "string";

const texts = (value) =>
  ({ true: (list) => list.every(named), false: () => false })[
    Array.isArray(value)
  ](value);

const mapped = (value) =>
  Object.prototype.toString.call(value) === "[object Object]";

const byid = { bullet: marker, branches: texts, global: mapped };

const rule = (id) =>
  ({ true: byid[id], false: number })[Object.hasOwn(byid, id)];

export const valid = (id, value) => rule(id)(value);
