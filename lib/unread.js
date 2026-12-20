import { readable } from "./files.js";

const keep = (files, ok, want) => files.filter((file, i) => ok[i] === want);

export const split = async (files, path) => {
  const ok = await Promise.all(files.map((file) => readable(path(file))));
  return { good: keep(files, ok, true), bad: keep(files, ok, false).map(path) };
};

export const report = (paths) =>
  paths.forEach((path) => console.error(`${path} cannot be read`));
