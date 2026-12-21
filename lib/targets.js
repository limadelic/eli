import {
  existsSync as exists,
  readdirSync as list,
  realpathSync as real,
  statSync as stat,
} from "node:fs";
import { resolve } from "node:path";
import { readable } from "./files.js";

const claudemd = /(^|\/)CLAUDE\.md$/;

const skill = /(^|\/)SKILL\.md$/;

const agent = /(^|\/)agents\/[^/]+\.md$/;

const regexes = [skill, agent, /(^|\/)CLAUDE\.local(\.[^/]+)?\.md$/, claudemd];

const lintable = (file) => regexes.some((re) => re.test(resolve(file)));

const kinds = [
  [/(^|\/)CLAUDE\.local\.md$/, "core"],
  [/(^|\/)CLAUDE\.local\.[^/]+\.md$/, "fork"],
  [claudemd, "claude"],
  [skill, "skill"],
  [agent, "agent"],
  [/^/, "skill"],
];

export const kindof = (file) => kinds.find(([re]) => re.test(resolve(file)))[1];

export const forked = (file) =>
  ({ true: "fork", false: "core" })[kindof(file) === "fork"];

const isdir = (arg) => stat(arg).isDirectory();

export const missing = (args) => args.filter((arg) => !exists(arg));

const keep = (file) => [lintable, isdir].some((test) => test(file));

const join = (dir, name) => `${dir.replace(/\/+$/, "")}/${name}`;

const first = (tests) => tests.find(([hit]) => hit)[1];

const none = [true, "none"];

const kind = (file, dir) => first([[file, "file"], [dir, "dir"], none]);

const target = (path) => kind(stat(path).isFile(), isdir(path));

const linked = (path) =>
  ({ true: target, false: () => "none" })[exists(path)](path);

const plain = (entry) => kind(entry.isFile(), entry.isDirectory());

const typed = (entry, path) =>
  ({ true: () => linked(path), false: () => plain(entry) })[
    entry.isSymbolicLink()
  ]();

const stop = (path) => [path];

const open = async (dir, seen) =>
  ({ true: walk, false: stop })[await readable(dir)](dir, seen);

const claim = (path, seen, here) =>
  ({ true: () => open(path, [...seen, here]), false: () => [] })[
    !seen.includes(here)
  ]();

const enter = (path, seen) => claim(path, seen, real(path));

const kid = {
  file: (path) => [path].filter(lintable),
  dir: enter,
  none: () => [],
};

const visit = (entry, dir, seen) => {
  const path = join(dir, entry.name);
  return kid[typed(entry, path)](path, seen);
};

const entries = (dir) => list(dir, { withFileTypes: true });

const walk = async (dir, here) =>
  (await Promise.all(entries(dir).map((entry) => visit(entry, dir, here))))
    .flat()
    .sort();

const top = (arg) =>
  ({ true: () => open(arg, [real(arg)]), false: () => stop(arg) })[
    isdir(arg)
  ]();

const admit = { true: () => true, false: keep };

export const targets = async (args, profiled) =>
  (await Promise.all(args.map(top)))
    .flat()
    .filter((file) => admit[profiled](file));
