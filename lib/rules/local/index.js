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

const ordered = [
  keyed,
  keylen,
  linelen,
  nodate,
  nohuman,
  swear,
  dupkey,
  cap,
  shape,
  index,
];

export const lines = ordered.map((mod) => mod.rule);

export const localrules = prefixed({
  cap,
  dupkey,
  index,
  keyed,
  keylen,
  linelen,
  nodate,
  nohuman,
  shape,
  swear,
});
