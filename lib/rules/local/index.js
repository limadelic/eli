import { blocks } from "../../blocks.js";
import * as cap from "./cap.js";
import * as dupkey from "./dupkey.js";
import * as index from "./locals.js";
import * as keyed from "./keyed.js";
import * as keylen from "./keylen.js";
import * as linelen from "./linelen.js";
import * as nodate from "./nodate.js";
import * as nohuman from "./nohuman.js";
import * as shape from "./shape.js";
import * as swear from "./swear.js";

const prefixed = (set) =>
  Object.fromEntries(
    Object.entries(set).map(([id, rule]) => [`local/${id}`, rule]),
  );

const fill = (rule, limit) => rule(limit);

export const lines = [
  keyed.rule,
  keylen.rule,
  fill(linelen.rule, blocks.local.linelen),
  nodate.rule,
  nohuman.rule,
  swear.rule,
  dupkey.rule,
  fill(cap.rule, blocks.local.cap),
  shape.rule,
  index.rule,
];

export const localrules = prefixed({
  cap: { check: cap.check, max: blocks.local.cap },
  dupkey,
  index,
  keyed,
  keylen,
  linelen: { check: linelen.check, max: blocks.local.linelen },
  nodate,
  nohuman,
  shape,
  swear,
});
