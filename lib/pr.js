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

const prlines = () => [...notwip(current()), ...strays(stray(branches()))];

export const pr = () => {
  const found = prlines();
  found.forEach((line) => console.log(line));
  return Math.min(found.length, 1);
};
