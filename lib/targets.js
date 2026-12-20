import {
  existsSync as exists,
  readdirSync as list,
  realpathSync as real,
  statSync as stat,
} from "node:fs";
import { resolve } from "node:path";
import { readable } from "./files.js";

const local = /CLAUDE\.local[^/]*\.md$/;

const claudemd = /(^|\/)CLAUDE\.md$/;

const skill = /(^|\/)SKILL\.md$/;

const agent = /(^|\/)agents\/[^/]+\.md$/;

const patterns = [skill, agent, local, claudemd];

const lintable = (file) => patterns.some((re) => re.test(resolve(file)));

const kinds = [
  [local, "local"],
  [claudemd, "claude"],
  [skill, "skill"],
  [agent, "agent"],
  [/^/, "skill"],
];

export const kindof = (file) => kinds.find(([re]) => re.test(resolve(file)))[1];

const isdir = (arg) => stat(arg).isDirectory();

const isfile = (file) => stat(file).isFile();

export const missing = (args) => args.filter((arg) => !exists(arg));

const keep = (file) => [lintable, isdir].some((test) => test(file));

const join = (dir, name) => `${dir.replace(/\/+$/, "")}/${name}`;

const first = (tests) => tests.find(([hit]) => hit)[1];

const none = [true, "none"];

const target = (path) =>
  first([[isdir(path), "dir"], [isfile(path), "file"], none]);

const linked = (ent, path) =>
  ({ true: target, false: () => "none" })[exists(path)](path);

const plain = (ent) =>
  first([[ent.isFile(), "file"], [ent.isDirectory(), "dir"], none]);

const typed = (ent, path) =>
  ({ true: linked, false: plain })[ent.isSymbolicLink()](ent, path);

const fresh = (path, seen) => !seen.includes(real(path));

const stop = (path) => [path];

const under = (dir, seen) => [...seen, real(dir)];

const open = async (dir, seen) =>
  ({ true: walk, false: stop })[await readable(dir)](dir, under(dir, seen));

const enter = (path, seen) =>
  ({ true: () => open(path, seen), false: () => [] })[fresh(path, seen)]();

const kid = {
  file: (path) => [path].filter(lintable),
  dir: enter,
  none: () => [],
};

const visit = (ent, dir, seen) => {
  const path = join(dir, ent.name);
  return kid[typed(ent, path)](path, seen);
};

const dirents = (dir) => list(dir, { withFileTypes: true });

const walk = async (dir, here) =>
  (await Promise.all(dirents(dir).map((ent) => visit(ent, dir, here))))
    .flat()
    .sort();

const expand = (path, seen) =>
  ({ true: open, false: stop })[isdir(path)](path, seen);

const admit = { true: () => true, false: keep };

const top = (arg) => expand(arg, []);

export const targets = async (args, profiled) =>
  (await Promise.all(args.map(top)))
    .flat()
    .filter((file) => admit[profiled](file));
