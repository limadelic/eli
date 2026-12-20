export const nofile = (path) => `no file ${path}`;

export const bail = (lines) => {
  lines.forEach((line) => console.error(line));
  process.exit(2);
};

export const quit = (lines) => {
  lines.forEach((line) => console.error(line));
  [lines].filter((rows) => rows.length).forEach(() => process.exit(2));
};
