import {
  isAlias as alias,
  isCollection as collection,
  isScalar as scalar,
  visit,
} from "yaml";
import { items } from "./skills.js";

const aliases = (parsed) => {
  const found = [];
  visit(parsed, { Alias: (key, node) => void found.push(node) });
  return found;
};

const dangling = (parsed) =>
  aliases(parsed).filter((node) => !node.resolve(parsed));

export const broken = (parsed) =>
  [...parsed.errors, ...dangling(parsed)].length > 0;

export const sound = (parsed) => !broken(parsed);

const hop = (tree) => (node) =>
  [...[node].filter(alias).map((x) => x.resolve(tree)), node].find(Boolean);

const values = (node) =>
  String([node, ...items(node)].filter(scalar).map((hit) => hit.value));

const field = (tree, id) => hop(tree)(tree.get(id, true));

export const value = (tree, id) => values(field(tree, id)).trim();

export const nested = (tree, id) => collection(field(tree, id));
