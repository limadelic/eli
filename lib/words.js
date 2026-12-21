export const commands = ["local", "rules", "skill"];

const patterns = (names) => names.filter((name) => !commands.includes(name));

const isword = (argv, names) => patterns(names).includes(argv[0]);

export const flagged = (argv, names) =>
  ({
    true: () => ["--pattern", ...argv],
    false: () => argv,
  })[isword(argv, names)]();

export const label = (argv, names) =>
  ({
    true: () => argv[0],
    false: () => "--pattern",
  })[isword(argv, names)]();
