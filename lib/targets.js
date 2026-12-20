import {
  existsSync as exists,
  readdirSync as list,
  statSync as stat,
} from "node:fs";
import { resolve } from "node:path";

const local = /CLAUDE\.local[^/]*\.md$/;

const patterns = [/(^|\/)SKILL\.md$/, /(^|\/)agents\/[^/]+\.md$/, local];

const lintable = (file) => patterns.some((re) => re.test(resolve(file)));

export const islocal = (file) => local.test(file);

const isdir = (arg) => stat(arg).isDirectory();

export const missing = (args) => args.filter((arg) => !exists(arg));

const walk = (dir) =>
  list(dir, { recursive: true })
    .sort()
    .map((file) => `${dir.replace(/\/+$/, "")}/${file}`);

const expand = {
  true: (dir) => walk(dir).filter(lintable),
  false: (file) => [file],
};

const admit = { true: () => true, false: lintable };

export const targets = (args, profiled) =>
  args
    .flatMap((arg) => expand[isdir(arg)](arg))
    .filter((file) => admit[profiled](file));
