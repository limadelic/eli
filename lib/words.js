export const profiles = ["skill", "local"];

export const session = (argv) =>
  [
    argv[0] === "local",
    [argv.length === 1, argv[1] === "fork"].some(Boolean),
  ].every(Boolean);

const profiled = (argv) =>
  ({
    true: () => !session(argv),
    false: () => profiles.includes(argv[0]),
  })[argv[0] === "local"]();

export const worded = (argv) =>
  ({
    true: () => ["--profile", ...argv],
    false: () => argv,
  })[profiled(argv)]();

const commands = [...profiles, "rules"];

export const iscommand = (name) => commands.includes(name);

const patterns = (names) => names.filter((name) => !iscommand(name));

const isword = (argv, names) => patterns(names).includes(argv[0]);

export const patterned = (argv, names) =>
  ({
    true: () => ["--pattern", ...argv],
    false: () => argv,
  })[isword(argv, names)]();

export const label = (argv, names) =>
  ({
    true: () => argv[0],
    false: () => "--pattern",
  })[isword(argv, names)]();
