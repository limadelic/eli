import * as keyed from "./keyed.js";
import * as nodate from "./nodate.js";
import * as nohuman from "./nohuman.js";

const prefixed = (set) =>
  Object.fromEntries(
    Object.entries(set).map(([id, rule]) => [`local/${id}`, rule]),
  );

export const rules = prefixed({ keyed, nodate, nohuman });
