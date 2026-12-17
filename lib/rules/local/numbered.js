const fence = (row) => /^ {0,3}(```|~~~)/.test(row);

const number = (text) =>
  text.split("\n").map((row, index) => ({ row, line: index + 1 }));

const before = (marks, index) =>
  marks.slice(0, index).reduce((sum, mark) => sum + mark, 0);

const fenced = (marks, index) => (before(marks, index) % 2) + marks[index] > 0;

export const numbered = (text) => {
  const rows = number(text);
  const marks = rows.map(({ row }) => Number(fence(row)));
  return rows.filter((item, index) => !fenced(marks, index));
};
