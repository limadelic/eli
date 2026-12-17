#!/usr/bin/env node
import fs from "node:fs";
import { homedir } from "node:os";
import { relative } from "node:path";
import { configure, invalid, load, unknown } from "../lib/config.js";
import { blank, frontmatter } from "../lib/frontmatter.js";
import { rules as localrules } from "../lib/rules/local/index.js";
import { islocal, targets } from "../lib/targets.js";

const argv = process.argv.slice(2);
const cwd = process.cwd();
const flags = ["--config", "--profile"];
const names = argv.filter(
  (arg, i) => ![arg, argv[i - 1]].some((part) => flags.includes(part)),
);
const home = fs.realpathSync(homedir());
const settings = load(argv, cwd, home);
const active = configure(settings);
const bad = invalid(argv, cwd, home);
const gone = unknown(argv, cwd, home);

const fire =
  (text) =>
  ({ id, check, max }) =>
    check(text, max).map((hit) => ({ id, ...hit }));

const localactive = Object.entries(localrules).map(([id, { check }]) => ({
  id,
  check,
}));

const scans = {
  skill: (text) => [...active.flatMap(fire(blank(text))), ...frontmatter(text)],
  local: (text) => localactive.flatMap(fire(text)),
};

const named = argv.flatMap((arg, i) =>
  [argv[i + 1]].slice(0, Number(arg === "--profile")),
);
const usage = named.filter((name) => !Object.keys(scans).includes(name));
const [profile] = named;
const kinds = { true: "local", false: "skill" };
const set = (file) =>
  [profile, kinds[islocal(file)]].find((name) => name !== undefined);

const lint = (file) =>
  scans[set(file)](fs.readFileSync(file, "utf8")).map((hit) => ({
    ...hit,
    path: relative(cwd, file),
  }));

const sized = ({ actual, max }) =>
  [actual, max].filter((part) => part !== undefined).join(" > ");

const detail = ({ message, ...hit }) => [message, sized(hit)].find(Boolean);

const found = bad.length || usage.length ? [] : targets(names).flatMap(lint);

usage.forEach((name) =>
  console.log(
    `usage: unknown profile ${JSON.stringify(name)}, use skill or local`,
  ),
);
bad.forEach(({ path, id, value }) =>
  console.log(
    `${relative(cwd, path)} ${id}: invalid value ${JSON.stringify(value)}`,
  ),
);
gone.forEach(({ path, id }) =>
  console.log(`${relative(cwd, path)} unknown rule ${id}`),
);
found.forEach((hit) =>
  console.log(`${hit.path}:${hit.line} ${hit.id}`, detail(hit)),
);

process.exitCode = Math.max(
  0,
  ...bad.map(() => 2),
  ...gone.map(() => 2),
  ...usage.map(() => 2),
  ...found.map(() => 1),
);
