import * as keyed from "./keyed.js";

const prefixed = (set) =>
  Object.fromEntries(
    Object.entries(set).map(([id, rule]) => [`local/${id}`, rule]),
  );

export const rules = prefixed({ keyed });
