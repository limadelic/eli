import { rule } from "./rule.js";
import { word } from "./word.js";

const keep = (name) => name !== "default";
const names = (context, node, key) =>
  [node[key], node.local]
    .map((part) => context.sourceCode.getText(part))
    .filter(keep);
const flag = (context, node) =>
  context.report({ node, message: "No alias, use the name." });
const act = { true: flag, false: () => undefined };
const plain = (context, node) =>
  word.test(context.sourceCode.getText(node.imported));
const differs = (context, node, key) =>
  new Set(names(context, node, key)).size > 1;
const verdict = (context, node, key, gate) =>
  [differs(context, node, key), gate(context, node)].every(Boolean);
const alias = (key, gate) => (context, node) =>
  act[verdict(context, node, key, gate)](context, node);

export default rule((context) => ({
  ImportSpecifier: (node) => alias("imported", plain)(context, node),
  ExportSpecifier: (node) => alias("exported", () => true)(context, node),
}));
