const heading = (row) => /^#+ /.test(row);
const unkeyed = (row) => /^- (?![^\s:]+: \S)/.test(row);

const numbered = (text) =>
  text.split("\n").map((row, index) => ({ row, line: index + 1 }));

const first = (rows) =>
  [rows.findIndex(({ row }) => heading(row)), rows.length].find((i) => i >= 0);

const under = (text) => {
  const rows = numbered(text);
  return rows.slice(first(rows) + 1);
};

export const check = (text) =>
  under(text)
    .filter(({ row }) => unkeyed(row))
    .map(({ line }) => ({ line, message: 'must be "- <key>: <words>"' }));
