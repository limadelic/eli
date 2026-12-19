import { rule } from "./rule.js";

const kinds = {
  ImportNamespaceSpecifier: () => true,
  ImportDefaultSpecifier: (decl) => decl.source.value.startsWith("node:"),
  ImportSpecifier: () => false,
};
const bound = (decl) => (variable) => kinds[variable.defs[0].node.type](decl);
const ids = (variable) => variable.references.map((ref) => ref.identifier);
const owns = (id) => id.parent.object === id;
const parent = (node) => node.parent;
const calls = (member) => member.parent.type === "CallExpression";
const callee = (member) => member.parent.callee === member;
const hits = (variable) =>
  ids(variable).filter(owns).map(parent).filter(calls).filter(callee);
const flagcall = (context) => (member) =>
  context.report({ node: member.parent, message: "Import the function." });
const scan = (context) => (variable) =>
  hits(variable).forEach(flagcall(context));
const qualified = (context) => (node) =>
  context.sourceCode
    .getDeclaredVariables(node)
    .filter(bound(node))
    .forEach(scan(context));

export default rule((context) => ({
  ImportDeclaration: qualified(context),
}));
