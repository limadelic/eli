import { rule } from "./rule.js";

const shebang = (comment) => comment.type === "Shebang";

const report = (context) => (comment) =>
  context.report({ loc: comment.loc, message: "No comments in code." });

const check = (context) => () => {
  const comments = context.sourceCode.getAllComments();
  comments.filter((comment) => !shebang(comment)).forEach(report(context));
};

export default rule((context) => ({ Program: check(context) }));
