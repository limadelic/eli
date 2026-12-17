export const numbered = (text) =>
  text.split("\n").map((row, index) => ({ row, line: index + 1 }));
