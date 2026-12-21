import { execFileSync as run } from "node:child_process";
import { when } from "./when.js";

const git = (...args) => run("git", args, { encoding: "utf8" });

const lines = (out) => out.split("\n").filter(Boolean);

const branches = () => lines(git("branch", "--format=%(refname:short)"));

const current = () => git("branch", "--show-current").trim();

const allowed = ["main", "wip", "done"];

const notwip = (now) => when(now !== "wip", `pr/branch is ${now}, use wip`);

const stray = (names) => names.filter((name) => !allowed.includes(name));

const strays = (bad) =>
  when(
    bad.length > 0,
    `pr/branches ${bad.join(", ")} is not main, wip or done`,
  );

const diff = (name) => git("diff", "--numstat", `main...${name}`);

const rows = (name) => lines(diff(name)).map((row) => row.split("\t"));

const added = (list) =>
  list
    .filter((row) => row[0] !== "-")
    .reduce((sum, row) => sum + Number(row[0]), 0);

const cut = (list) => [
  ...when(list.length >= 100, `${list.length} files`),
  ...when(added(list) >= 5000, `${added(list)} lines`),
];

const over = (name) => cut(rows(name)).slice(0, 1);

const nodone = (names, size) =>
  when(!names.includes("done"), `pr/size wip has ${size} and no done`);

const wipsize = (names) =>
  names
    .filter((name) => name === "wip")
    .flatMap(() => over("wip"))
    .flatMap((size) => nodone(names, size));

const donesize = (names) =>
  names
    .filter((name) => name === "done")
    .flatMap(() => over("done"))
    .map((size) => `pr/size done has ${size}`);

const sizes = (names) => [...wipsize(names), ...donesize(names)];

const prlines = () => {
  const names = branches();
  return [...notwip(current()), ...strays(stray(names)), ...sizes(names)];
};

export const pr = () => {
  const found = prlines();
  found.forEach((line) => console.log(line));
  return Math.min(found.length, 1);
};
