#!/usr/bin/env node
import { realpathSync as real } from "node:fs";
import { homedir } from "node:os";
import { complain } from "../lib/complain.js";
import {
  configure,
  invalid,
  layers,
  load,
  lost,
  torn,
  unknown,
} from "../lib/config.js";
import { faulty } from "../lib/entries.js";
import { flags } from "../lib/flags.js";
import { lint, show, sorted } from "../lib/hits.js";
import { local } from "../lib/local.js";
import { solo } from "../lib/pattern.js";
import { choose, misuse } from "../lib/profile.js";
import { nofile, quit } from "../lib/quit.js";
import { lines } from "../lib/rules/local/index.js";
import { scans } from "../lib/scans.js";
import { missing, targets } from "../lib/targets.js";
import { report, split } from "../lib/unread.js";

const argv = process.argv.slice(2);
const cwd = process.cwd();
const names =
  argv[0] === "local"
    ? local(argv)
    : argv.filter(
        (arg, i) => ![arg, argv[i - 1]].some((part) => flags.includes(part)),
      );
const usage = misuse(argv);
const skip = ["--rules", "--pattern"].some((flag) => argv.includes(flag));
const stop = skip ? [] : missing(names);
quit(usage);
quit([...lost(argv, cwd), ...stop].map(nofile));
const stack = await layers(argv, cwd, real(homedir()));
if (argv.includes("--pattern")) {
  if (complain(cwd, stack)) process.exit(2);
  const { rows, files } = solo(argv, names, stack);
  const linters = scans(configure(load(stack)));
  const { good, bad } = await split(files, ({ path }) => path);
  const hits = good.flatMap(({ kind, path }) => lint(linters, kind, path));
  rows.forEach((row) => console.log(row));
  show(sorted(hits));
  report(bad);
  process.exit(bad.length ? 2 : Math.min(rows.length + hits.length, 1));
}
if (argv.includes("--rules")) {
  const files = names.length ? ["usage: --rules takes no files"] : [];
  quit(files);
  lines.forEach((line) => console.log(line));
  process.exit(0);
}

const active = configure(load(stack));
const bad = invalid(stack);
const gone = unknown(stack);
const broken = [...torn(stack), ...faulty(stack)];

const table = scans(active);

const profiled = argv.includes("--profile");
const halted = bad.length || broken.length;
const { good, bad: unread } = await split(
  halted ? [] : targets(names, profiled),
  (file) => file,
);
const found = sorted(
  good.flatMap((file) => lint(table, choose(argv, file), file)),
);

complain(cwd, stack);
show(found);
report(unread);

process.exitCode = Math.max(
  0,
  ...broken.map(() => 2),
  ...bad.map(() => 2),
  ...gone.map(() => 2),
  ...unread.map(() => 2),
  ...found.map(() => 1),
);

if (argv[0] === "local" && process.exitCode === 0)
  console.log(`${names[0]} is clean`);
