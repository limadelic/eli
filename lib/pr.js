import { spawnSync as run } from "node:child_process";
import { when } from "./when.js";
import { sizes } from "./prsize.js";

const quiet = { encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] };

const git = (...args) => run("git", args, quiet).stdout;

const probe = (...args) => run("git", args, quiet).status;

const lines = (out) => out.split("\n").filter(Boolean);

const branches = () =>
  lines(git("for-each-ref", "refs/heads", "--format=%(refname:short)"));

const current = () => git("branch", "--show-current").trim();

const label = (now) => ({ true: "detached", false: now })[now === ""];

const allowed = ["main", "wip", "done"];

const notwip = (now) =>
  when(now !== "wip", `pr/branch is ${label(now)}, use wip`);

const stray = (names) => names.filter((name) => !allowed.includes(name));

const strays = (bad) =>
  when(
    bad.length > 0,
    `pr/branches ${bad.join(", ")} is not main, wip or done`,
  );

const hasremote = (name) =>
  probe("rev-parse", "--verify", "--quiet", `refs/remotes/origin/${name}`) ===
  0;

const hasorigin = () => hasremote("main");

const base = () => ({ true: "origin/main", false: "main" })[hasorigin()];

const remoted = {
  done: () => hasremote("done"),
  wip: () => false,
};

const tip = (name) =>
  ({ true: `origin/${name}`, false: name })[remoted[name]()];

const diff = (name) => git("diff", "--numstat", `${base()}...${tip(name)}`);

const rows = (name) => lines(diff(name)).map((row) => row.split("\t"));

const checks = (names) => [
  ...notwip(current()),
  ...strays(stray(names)),
  ...sizes(names, rows),
];

const inrepo = () =>
  String(git("rev-parse", "--is-inside-work-tree")).trim() === "true";

const missing = () => ["pr/main is missing"];

const hasmain = (names) =>
  ({ true: true, false: hasorigin() })[names.includes("main")];

const withmain = (names) =>
  ({ true: () => checks(names), false: missing })[hasmain(names)]();

const withdone = (names) => [
  ...new Set([...names, ...when(hasremote("done"), "done")]),
];

const branchlines = () => withmain(withdone(branches()));

const prlines = () =>
  ({ true: branchlines, false: () => ["pr/repo is not a git repo"] })[
    inrepo()
  ]();

export const pr = () => {
  const found = prlines();
  found.forEach((line) => console.log(line));
  return Math.min(found.length, 1);
};
