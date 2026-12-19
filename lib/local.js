const shape = /^local(?: fork ([^\s/]+))?$/;

const file = ([, name]) =>
  ["CLAUDE.local", name, "md"].filter(Boolean).join(".");

const matches = (argv) => [shape.exec(argv.join(" "))].filter(Boolean);

export const local = (argv) => matches(argv).map(file);
