#!/usr/bin/env node
import { code, complain, halted } from "../lib/complain.js";
import { configure, layers, load } from "../lib/config.js";
import { hearth } from "../lib/files.js";
import { lint, show, sorted } from "../lib/hits.js";
import { known } from "../lib/kinds.js";
import { local } from "../lib/local.js";
import { sealed, solo } from "../lib/pattern.js";
import { pr } from "../lib/pr.js";
import { nofile, quit } from "../lib/quit.js";
import { printkind } from "../lib/rules/command.js";
import { localrules, modes } from "../lib/rules/local/index.js";
import { scans } from "../lib/scans.js";
import { kindof, missing, targets } from "../lib/targets.js";
import { report, split } from "../lib/unread.js";
import { sift } from "../lib/walls.js";
import { parse } from "../lib/words.js";

const typed = process.argv.slice(2);
const cwd = process.cwd();
const early = parse(typed, []);
quit(early.error);
if (early.kind) printkind(early.kind);
const stack = await layers(cwd, hearth());
const words = parse(typed, known(stack));
quit(words.error);
if (words.pr) process.exit(pr());
const names = words.bare ? local(words) : words.paths;
const stop = words.pattern ? [] : missing(names);
quit(stop.map(nofile));
if (words.pattern) {
  const locked = await sealed(words.name, names, stack);
  const { gaps, files } = solo(words.name, names, stack, locked);
  const linters = scans(configure(load(stack)), localrules);
  complain(cwd, stack);
  const { good, bad } = await split(files, ({ fs }) => fs);
  const { rows, walled } = await sift(gaps);
  const unread = bad.map(({ path }) => path);
  const blocked = [...new Set([...unread, ...walled, ...locked])];
  const hits = good.flatMap(({ kind, fs, path }) =>
    lint(linters, kind, fs, path),
  );
  rows.forEach((row) => console.log(row));
  show(sorted(hits));
  report(blocked);
  process.exit(code(stack, blocked, [...rows, ...hits]));
}

const active = configure(load(stack));

const table = scans(active, modes[words.mode] ?? localrules);

const { good, bad: unread } = await split(
  halted(stack) ? [] : await targets(names, words.pick !== kindof),
  (file) => file,
);
const found = sorted(
  good.flatMap((file) => lint(table, words.pick(file), file, file)),
);

complain(cwd, stack);
show(found);
report(unread);

process.exitCode = code(stack, unread, found);

if (words.bare && process.exitCode === 0) console.log(`${names[0]} is clean`);
