export const words = { local: "local", rules: "rules", skill: "skill" };

export const commands = Object.keys(words);

export const profiles = commands.filter((word) => words[word] !== "rules");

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
