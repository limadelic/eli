import { hit, read, ruled } from "./section.js";

const pattern = /^- role: \S/;

const roles = (text) =>
  read(text).filter(({ row }) =>
    [ruled(row), pattern.test(row)].every(Boolean),
  );

const message = "only an idol or core has a role";

export const rule =
  "- Only an idol or core local has a role line, " +
  "and it must have one (eli local role).";

export const check = (text) =>
  roles(text).map(({ line }) => hit(line, message));

export const need = (text) =>
  [roles(text)]
    .filter((list) => !list.length)
    .map(() => ({ id: "local/role", ...hit(1, "needs a role line") }));

export const roled = { core: need, fork: () => [] };
