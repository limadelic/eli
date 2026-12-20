import { parse } from "yaml";
import { clean, isobj } from "./entries.js";

const map = ({ text }) => Object(parse(text)).patterns;

const own = (layer) => clean(map(layer));

const keys = (layer) =>
  [map(layer)].filter(isobj).flatMap((value) => Object.keys(value));

const owned = (stack) => stack.filter(({ ok }) => ok).reverse();

export const pooled = (stack) => Object.assign({}, ...owned(stack).map(own));

export const names = (stack) => owned(stack).flatMap(keys);
