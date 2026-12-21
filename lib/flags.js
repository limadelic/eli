export const flags = ["--config", "--pattern", "--profile", "--rules"];

export const dashed = (arg) => arg.startsWith("--");

export const flaglike = (arg) => /^-./.test(arg);

export const blank = (arg) => arg === "";

export const unlisted = (label, known, use) => [
  (name) => ![undefined, ...known].includes(name),
  (name) => `usage: unknown ${label} ${JSON.stringify(name)}, ${use}`,
];

export const after = (flag) => (argv) =>
  argv
    .map((arg, i) => [arg, argv[i + 1]])
    .filter(([arg]) => arg === flag)
    .map(([, value]) => value);
