#!/usr/bin/env node
import { readFileSync as slurp, realpathSync as real } from "node:fs";
import { homedir } from "node:os";
import { relative } from "node:path";
import { configure, invalid, load, lost, unknown } from "../lib/config.js";
import { blank, frontmatter } from "../lib/frontmatter.js";
import { local } from "../lib/local.js";
import { choose, misuse } from "../lib/profile.js";
import { nofile, quit } from "../lib/quit.js";
import { lines, localrules } from "../lib/rules/local/index.js";
import { missing, targets } from "../lib/targets.js";

const argv = process.argv.slice(2);
const cwd = process.cwd();
const flags = ["--config", "--profile", "--rules"];
const names =
  argv[0] === "local"
    ? local(argv)
    : argv.filter(
        (arg, i) => ![arg, argv[i - 1]].some((part) => flags.includes(part)),
      );
const usage = misuse(argv);
if (!usage.length) quit(lost(argv, cwd).map(nofile));
if (argv.includes("--rules")) {
  const files = names.length ? ["usage: --rules takes no files"] : [];
  const problems = usage.length ? usage : files;
  if (problems.length) {
    problems.forEach((line) => console.log(line));
    process.exit(2);
  }
  lines.forEach((line) => console.log(line));
  process.exit(0);
}

if (!usage.length) quit(missing(names).map(nofile));

const home = real(homedir());
const settings = load(argv, cwd, home);
const active = configure(settings);
const bad = invalid(argv, cwd, home);
const gone = unknown(argv, cwd, home);

const fire =
  (text) =>
  ({ id, check, max }) =>
    check(text, max).map((hit) => ({ id, ...hit }));

const scans = {
  skill: (text) => [...active.flatMap(fire(blank(text))), ...frontmatter(text)],
  local: (text) =>
    Object.entries(localrules).flatMap(([id, rule]) =>
      fire(text)({ id, ...rule }),
    ),
};

const lint = (file) =>
  scans[choose(argv, file)](slurp(file, "utf8")).map((hit) => ({
    ...hit,
    path: file,
  }));

const detail = ({ actual, max }) =>
  [actual, max].filter((part) => part !== undefined).join(" > ");

const profiled = argv.includes("--profile");
const byfile = (a, b) => a.path.localeCompare(b.path);
const byline = (a, b) => a.line - b.line;
const byid = (a, b) => a.id.localeCompare(b.id);
const order = (a, b) =>
  [byfile(a, b), byline(a, b), byid(a, b), 0].find((diff) => diff !== 0);
const found = (
  bad.length || usage.length ? [] : targets(names, profiled).flatMap(lint)
).toSorted(order);

usage.forEach((line) => console.log(line));
bad.forEach(({ path, id, value }) =>
  console.log(
    `${relative(cwd, path)} ${id}: invalid value ${JSON.stringify(value)}`,
  ),
);
gone.forEach(({ path, id }) =>
  console.log(`${relative(cwd, path)} unknown rule ${id}`),
);
found.forEach((hit) =>
  console.log(
    `${hit.path}:${hit.line} ${hit.id}`,
    [hit.message, detail(hit)].find(Boolean),
  ),
);

process.exitCode = Math.max(
  0,
  ...bad.map(() => 2),
  ...gone.map(() => 2),
  ...usage.map(() => 2),
  ...found.map(() => 1),
);

if (argv[0] === "local" && process.exitCode === 0)
  console.log(`${names[0]} is clean`);
