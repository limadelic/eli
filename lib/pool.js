import { parse } from "yaml";
import { clean } from "./entries.js";

const own = ({ text }) => clean(Object(parse(text)).patterns);

const owned = (stack) =>
  stack
    .filter(({ ok }) => ok)
    .reverse()
    .map(own);

export const pooled = (stack) => Object.assign({}, ...owned(stack));
