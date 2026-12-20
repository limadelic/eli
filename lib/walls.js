import { constants } from "node:fs";
import { access } from "node:fs/promises";
import { dir, expand } from "./files.js";

const up = (folder) => folder.replace(/\/$/, "");

const nest = (folder, parts) =>
  parts.map((part, i) => [up(folder), ...parts.slice(0, i + 1)].join("/"));

export const chain = (folder, file) => {
  const parts = file.split("/").slice(0, -1);
  return [...nest(folder, parts).reverse(), up(folder)];
};

const enter = (path) =>
  access(expand(path), constants.X_OK).then(
    () => true,
    () => false,
  );

const lock = async (dirs) => {
  const live = dirs.filter(dir);
  const ok = await Promise.all(live.map(enter));
  return live.filter((path, i) => !ok[i]).slice(0, 1);
};

export const sift = async (gaps) => {
  const locks = await Promise.all(gaps.map(({ dirs }) => lock(dirs)));
  const rows = gaps.filter((gap, i) => !locks[i].length).map(({ row }) => row);
  return { rows, walled: [...new Set(locks.flat())] };
};
