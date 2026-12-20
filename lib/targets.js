import {
  existsSync as exists,
  lstatSync as lstat,
  readdirSync as list,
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

const sub = (path) => lstat(path).isDirectory();

const wanted = (path) => [sub, isfile].some((test) => test(path));

const names = (dir) =>
  list(dir)
    .sort()
    .map((name) => join(dir, name));

const kids = (dir) => names(dir).filter(exists).filter(wanted);

const stop = (path) => [path];

const dirs = {
  true: async (dir) => ({ true: walk, false: stop })[await readable(dir)](dir),
  false: stop,
};

const expand = (path) => dirs[isdir(path)](path);

const walk = async (dir) =>
  (await Promise.all(kids(dir).map(expand))).flat().sort().filter(keep);

const admit = { true: () => true, false: keep };

export const targets = async (args, profiled) =>
  (await Promise.all(args.map(expand)))
    .flat()
    .filter((file) => admit[profiled](file));
