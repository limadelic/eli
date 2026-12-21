#!/usr/bin/env node
import { code, complain, halted } from "../lib/complain.js";
import { configure, layers, load, lost } from "../lib/config.js";
import { hearth } from "../lib/files.js";
import { flags } from "../lib/flags.js";
import { lint, show, sorted } from "../lib/hits.js";
import { local } from "../lib/local.js";
import { known } from "../lib/kinds.js";
import { sealed, solo } from "../lib/pattern.js";
import { choose, misuse, pathless } from "../lib/profile.js";
import { nofile, quit } from "../lib/quit.js";
import { printkind, rulesmisuse } from "../lib/rules/command.js";
import { scans } from "../lib/scans.js";
import { missing, targets } from "../lib/targets.js";
import { report, split } from "../lib/unread.js";
import { sift } from "../lib/walls.js";
import { label, patterned, session, worded } from "../lib/words.js";

const typed = process.argv.slice(2);
const argv = worded(typed);
const cwd = process.cwd();
if (argv[0] === "rules") {
  quit(rulesmisuse(argv));
  printkind(argv[1]);
}
const stack = await layers(argv, cwd, hearth());
const args = patterned(argv, known(stack));
const names =
  argv[0] === "local"
    ? local(argv)
    : args.filter(
        (arg, i) => ![arg, args[i - 1]].some((part) => flags.includes(part)),
      );
const usage = [...misuse(args), ...pathless(typed, names)];
const skip = ["--rules", "--pattern"].some((flag) => args.includes(flag));
const stop = skip ? [] : missing(names);
quit(usage);
quit([...lost(argv, cwd), ...stop].map(nofile));
if (args.includes("--pattern")) {
  const locked = await sealed(args, names, stack);
  const word = label(argv, known(stack));
  const { gaps, files } = solo(args, names, stack, locked, word);
  const linters = scans(configure(load(stack)));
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
if (args.includes("--rules")) {
  const files = names.length ? ["usage: --rules takes no files"] : [];
  quit(files);
  printkind("local");
}

const active = configure(load(stack));

const table = scans(active);

const profiled = args.includes("--profile");
const { good, bad: unread } = await split(
  halted(stack) ? [] : await targets(names, profiled),
  (file) => file,
);
const found = sorted(
  good.flatMap((file) => lint(table, choose(args, file), file, file)),
);

complain(cwd, stack);
show(found);
report(unread);

process.exitCode = code(stack, unread, found);

if (session(typed) && process.exitCode === 0)
  console.log(`${names[0]} is clean`);
