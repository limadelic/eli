export const nofile = (path) => `no file ${path}`;

export const quit = (lines) => {
  lines.forEach((line) => console.error(line));
  [lines].filter((rows) => rows.length).forEach(() => process.exit(2));
};
