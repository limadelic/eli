import { lists } from "./local/index.js";

export const printkind = (kind) => {
  lists[kind].forEach((line) => console.log(line));
  process.exit(0);
};
