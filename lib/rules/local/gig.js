import { hit } from "./section.js";
import { lines, needed } from "./keyline.js";

export const rule =
  "- An idol, core or solo local may have a gig line, " +
  "a fork never (eli local gig needs one).";

export const need = needed("gig");

const hits = (text) =>
  lines("gig", text).map(({ line }) => hit(line, "a fork has no gig"));

export const check = (text, max, kind) =>
  ({ true: () => hits(text), false: () => [] })[kind === "fork"]();
