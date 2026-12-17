const heading = (row) => /^#+ /.test(row);
const locals = "# Locals";

const headed = (rows) => rows.map(({ row }) => row).filter(heading);
const title = (rows, index) => headed(rows.slice(0, index + 1)).at(-1);

export const under = (name) => (rows) =>
  rows.filter((item, index) => title(rows, index) === name);

export const within = under(locals);

export const outside = (rows) =>
  rows.filter((item, index) => title(rows, index) !== locals);
