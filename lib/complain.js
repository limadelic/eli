import { relative } from "node:path";
import { invalid, torn, unknown } from "./config.js";

const broke =
  (cwd) =>
  ({ path, why }) =>
    `${relative(cwd, path)} ${why}`;

const bad =
  (cwd) =>
  ({ path, id, value }) =>
    `${relative(cwd, path)} ${id}: invalid value ${JSON.stringify(value)}`;

const gone =
  (cwd) =>
  ({ path, id }) =>
    `${relative(cwd, path)} unknown rule ${id}`;

const notes = (cwd, stack) => [
  ...torn(stack).map(broke(cwd)),
  ...invalid(stack).map(bad(cwd)),
  ...unknown(stack).map(gone(cwd)),
];

export const complain = (cwd, stack) => {
  const all = notes(cwd, stack);
  all.forEach((note) => console.error(note));
  return all.length;
};
