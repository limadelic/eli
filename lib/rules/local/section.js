export const heading = (row) => /^#+ /.test(row);
export const ruled = (row) => /^- /.test(row);

export const locals = "# Locals";
export const riley = "## Riley";
export const todo = "## Todo";
export const rules = "## Rules";

export const sections = [riley, todo, rules, locals];

export const headed = (rows) => rows.filter(({ row }) => heading(row));

const latest = (rows, index) =>
  headed(rows.slice(0, index + 1))
    .map(({ row }) => row)
    .at(-1);

export const sectioned = (rows) =>
  rows.map((item, index) => ({ ...item, section: latest(rows, index) }));

export const under = (name) => (rows) =>
  sectioned(rows).filter((item) => item.section === name);

export const within = under(locals);

export const listed = (rows) =>
  [...under(todo)(rows), ...under(rules)(rows)].sort((a, b) => a.line - b.line);

export const outside = (rows) =>
  sectioned(rows).filter((item) => item.section !== locals);
