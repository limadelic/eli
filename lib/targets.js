import fs from "node:fs";
import { join } from "node:path";

const local = /CLAUDE\.local[^/]*\.md$/;

const patterns = [/(^|\/)SKILL\.md$/, /(^|\/)agents\/[^/]+\.md$/, local];

const lintable = (file) => patterns.some((re) => re.test(file));

export const islocal = (file) => local.test(file);

const isdir = (arg) => fs.statSync(arg).isDirectory();

const walk = (dir) =>
  fs
    .readdirSync(dir, { recursive: true })
    .sort()
    .map((file) => join(dir, file));

const expand = {
  true: (dir) => walk(dir).filter(lintable),
  false: (file) => [file],
};

const admit = { true: () => true, false: lintable };

export const targets = (args, profiled) =>
  args
    .flatMap((arg) => expand[isdir(arg)](arg))
    .filter((file) => admit[profiled](file));
