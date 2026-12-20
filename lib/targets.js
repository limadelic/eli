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

const wanted = (path) => [isdir, isfile].some((test) => test(path));

const fresh = (seen) => (path) => !seen.includes(real(path));

const names = (dir) =>
  list(dir)
    .sort()
    .map((name) => join(dir, name));

const kids = (dir, seen) =>
  names(dir).filter(exists).filter(wanted).filter(fresh(seen));

const stop = (path) => [path];

const under = (dir, seen) => [...seen, real(dir)];

const dirs = {
  true: async (dir, seen) =>
    ({ true: walk, false: stop })[await readable(dir)](dir, under(dir, seen)),
  false: stop,
};

const expand = (path, seen) => dirs[isdir(path)](path, seen);

const walk = async (dir, here) =>
  (await Promise.all(kids(dir, here).map((kid) => expand(kid, here))))
    .flat()
    .sort()
    .filter(keep);

const admit = { true: () => true, false: keep };

const top = (arg) => expand(arg, []);

export const targets = async (args, profiled) =>
  (await Promise.all(args.map(top)))
    .flat()
    .filter((file) => admit[profiled](file));
