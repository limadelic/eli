import {
  isAlias as alias,
  isCollection as collection,
  isScalar as scalar,
  visit,
} from "yaml";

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

const resolved = (tree, node) =>
  [node].filter(alias).map((x) => x.resolve(tree));

const first = (list) => list.find(Boolean);

const hop = (tree) => (node) => first([...resolved(tree, node), node]);

const values = (node) => String([node].filter(scalar).map((hit) => hit.value));

const field = (tree, id) => hop(tree)(tree.get(id, true));

export const value = (tree, id) => values(field(tree, id)).trim();

export const nested = (tree, id) => collection(field(tree, id));
