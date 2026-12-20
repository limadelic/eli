import { chain } from "./walls.js";

const home = (file) => file.startsWith("~/");

const at = (folder, file) => [folder.replace(/\/$/, ""), file].join("/");

export const place = (folder, file) =>
  ({ true: () => file, false: () => at(folder, file) })[home(file)]();

const walls = {
  true: (folder, file) => chain("~", file.slice(2)),
  false: chain,
};

export const walk = (folder, file) => walls[home(file)](folder, file);
