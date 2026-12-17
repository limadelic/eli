import * as cap from "./cap.js";
import * as dupkey from "./dupkey.js";
import * as index from "./locals.js";
import * as keyed from "./keyed.js";
import * as nodate from "./nodate.js";
import * as nohuman from "./nohuman.js";
import * as riley from "./riley.js";
import * as swear from "./swear.js";

const prefixed = (set) =>
  Object.fromEntries(
    Object.entries(set).map(([id, rule]) => [`local/${id}`, rule]),
  );

export const rules = prefixed({
  cap,
  dupkey,
  index,
  keyed,
  nodate,
  nohuman,
  riley,
  swear,
});
