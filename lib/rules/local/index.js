import { blocks } from "../../blocks.js";
import * as cap from "./cap.js";
import * as dupkey from "./dupkey.js";
import * as fork from "./fork.js";
import * as index from "./locals.js";
import * as keyed from "./keyed.js";
import * as keylen from "./keylen.js";
import * as linelen from "./linelen.js";
import * as nodate from "./nodate.js";
import * as nohuman from "./nohuman.js";
import * as once from "./once.js";
import * as role from "./role.js";
import * as shape from "./shape.js";
import * as swear from "./swear.js";

const hitid = (name) => ({ id: `local/${name}`, ...blocks.local[name] }).id;

const named = (set) =>
  Object.fromEntries(
    Object.entries(set).map(([name, rule]) => [hitid(name), rule]),
  );

const { rule: steplen } = linelen;
const { rule: stepcap } = cap;

const shared = [
  keyed.rule,
  keylen.rule,
  steplen(blocks.local.step),
  nodate.rule,
  nohuman.rule,
  swear.rule,
  dupkey.rule,
  stepcap(blocks.local.steps),
];

export const lists = {
  core: [...shared, shape.rule, once.rule, index.rule],
  fork: [...shared, fork.rule, once.rule],
  local: [...shared, shape.rule, fork.rule, once.rule, index.rule, role.rule],
};

export const localrules = named({
  steps: { check: cap.check, max: blocks.local.steps },
  dupkey,
  index,
  keyed,
  keylen,
  step: { check: linelen.check, max: blocks.local.step },
  nodate,
  nohuman,
  role,
  shape,
  swear,
});

export const rolerules = {
  ...localrules,
  "local/role": { check: role.need },
};
