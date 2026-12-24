import { when } from "./when.js";

const base = ["main", "wip", "done"];

export const allowed = (extra) => [...base, ...extra];

const head = (names) => names.slice(0, -1).join(", ");

const listed = (names) => `${head(names)} or ${names.at(-1)}`;

const bad = (names, extra) =>
  names.filter((name) => !allowed(extra).includes(name));

const message = (names, extra) => {
  const list = listed(allowed(extra));
  return `pr/branches ${bad(names, extra).join(", ")} is not ${list}`;
};

export const strays = (names, extra) =>
  when(bad(names, extra).length > 0, message(names, extra));
