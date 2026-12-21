import { resolve } from "node:path";
import { real } from "./files.js";
import { nofile, quit } from "./quit.js";

const file = (name) =>
  resolve(["CLAUDE.local", name, "md"].filter(Boolean).join("."));

export const local = ({ name }) => {
  const files = [file(name)];
  quit(files.filter((path) => !real(path)).map(nofile));
  return files;
};
