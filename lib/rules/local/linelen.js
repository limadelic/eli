import { numbered } from "./numbered.js";
import { listed, ruled } from "./section.js";

const limit = 200;
const long = ({ row }) => [...row].length > limit;

export const rule = "- A row in Todo or Rules has 200 characters or fewer.";

export const check = (text) =>
  listed(numbered(text))
    .filter(({ row }) => ruled(row))
    .filter(long)
    .map(({ line }) => ({ line, message: "over 200 characters" }));
