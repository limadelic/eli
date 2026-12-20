import { parse } from "yaml";

const own = ({ text }) => Object.assign({}, Object(parse(text)).patterns);

const owned = (stack) =>
  stack
    .filter(({ ok }) => ok)
    .reverse()
    .map(own);

export const pooled = (stack) => Object.assign({}, ...owned(stack));
