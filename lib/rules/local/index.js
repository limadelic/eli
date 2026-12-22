import { blocks } from "../../blocks.js";
import * as cap from "./cap.js";
import * as dupkey from "./dupkey.js";
import * as fork from "./fork.js";
import * as gig from "./gig.js";
import * as locals from "./locals.js";
import * as keyed from "./keyed.js";
import * as keylen from "./keylen.js";
import * as linelen from "./linelen.js";
import * as nodate from "./nodate.js";
import * as nohuman from "./nohuman.js";
import * as once from "./once.js";
import * as plans from "./plans.js";
import { keyline, localid } from "./keyline.js";
import * as shape from "./shape.js";
import * as swear from "./swear.js";

const role = keyline("role", "an idol or core");

const blockid = (name) => Object(blocks.local[name]).id;

const hitid = (name) => [blockid(name), localid(name)].find(Boolean);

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
  core: [...shared, shape.rule, once.rule, locals.rule, gig.rule],
  fork: [...shared, fork.rule, plans.rule, once.rule, gig.rule],
  local: [
    ...shared,
    shape.rule,
    fork.rule,
    once.rule,
    locals.rule,
    role.rule,
    gig.rule,
  ],
};

export const localrules = named({
  steps: { check: cap.check, max: blocks.local.steps },
  dupkey,
  index: locals,
  keyed,
  keylen,
  step: { check: linelen.check, max: blocks.local.step },
  nodate,
  nohuman,
  plans,
  role,
  gig,
  shape,
  swear,
});

const onlyneed = (name, check) => ({
  ...localrules,
  [localid(name)]: { check },
});

const gigkind = (text, max, kind) =>
  ({ true: gig.check, false: gig.need })[kind === "fork"](text, max, kind);

export const modes = {
  role: onlyneed("role", role.need),
  gig: onlyneed("gig", gigkind),
};
