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
import * as shape from "./shape.js";
import * as swear from "./swear.js";

const hitid = (name) => ({ id: `local/${name}`, ...blocks.local[name] }).id;

const named = (set) =>
  Object.fromEntries(
    Object.entries(set).map(([name, rule]) => [hitid(name), rule]),
  );

const { rule: steplen } = linelen;
const { rule: stepcap } = cap;

export const lines = [
  keyed.rule,
  keylen.rule,
  steplen(blocks.local.step),
  nodate.rule,
  nohuman.rule,
  swear.rule,
  dupkey.rule,
  stepcap(blocks.local.steps),
  shape.rule,
  fork.rule,
  index.rule,
];

export const kinds = {
  core: lines.filter((line) => line !== fork.rule),
  fork: [...lines.slice(0, lines.indexOf(shape.rule)), fork.rule],
  local: lines,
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
  shape,
  swear,
});
