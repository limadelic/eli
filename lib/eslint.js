import stylistic from "@stylistic/eslint-plugin";

const shebang = (comment) => comment.type === "Shebang";

const report = (context) => (comment) =>
  context.report({ loc: comment.loc, message: "No comments in code." });

const check = (context) => () => {
  const comments = context.sourceCode.getAllComments();
  comments.filter((comment) => !shebang(comment)).forEach(report(context));
};

const nocomments = {
  meta: { type: "problem", schema: [] },
  create: (context) => ({ Program: check(context) }),
};
const keep = (name) => name !== "default";
const names = (context, node, key) =>
  [node[key], node.local]
    .map((part) => context.sourceCode.getText(part))
    .filter(keep);
const flag = (context, node) =>
  context.report({ node, message: "No alias, use the name." });
const act = { true: flag, false: () => undefined };
const word = /^[a-z]+$/;
const plain = (context, node) =>
  word.test(context.sourceCode.getText(node.imported));
const differs = (context, node, key) =>
  new Set(names(context, node, key)).size > 1;
const verdict = (context, node, key, gate) =>
  [differs(context, node, key), gate(context, node)].every(Boolean);
const alias = (key, gate) => (context, node) =>
  act[verdict(context, node, key, gate)](context, node);

const noalias = {
  meta: { type: "problem", schema: [] },
  create: (context) => ({
    ImportSpecifier: (node) => alias("imported", plain)(context, node),
    ExportSpecifier: (node) => alias("exported", () => true)(context, node),
  }),
};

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

const noqualified = {
  meta: { type: "problem", schema: [] },
  create: (context) => ({ ImportDeclaration: qualified(context) }),
};

export default [
  {
    files: ["**/*.js"],
    languageOptions: { ecmaVersion: "latest", sourceType: "module" },
    plugins: {
      "@stylistic": stylistic,
      local: { rules: { nocomments, noalias, noqualified } },
    },
    linterOptions: { noInlineConfig: true },
    rules: {
      "max-lines-per-function": ["error", { max: 5 }],
      "max-lines": ["error", { max: 100 }],
      complexity: ["error", 1],
      "max-depth": ["error", 2],
      "max-params": ["error", 5],
      "@stylistic/max-len": ["error", 80],
      "id-match": ["error", word.source],
      "no-negated-condition": "error",
      "no-debugger": "error",
      "no-unused-expressions": "error",
      "no-unused-vars": "error",
      "no-self-compare": "error",
      "no-constant-condition": "error",
      "no-constant-binary-expression": "error",
      "local/nocomments": "error",
      "local/noalias": "error",
      "local/noqualified": "error",
    },
  },
];
