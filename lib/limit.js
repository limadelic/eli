import { tree } from "./md.js";

const report = (max, all) => (item) => ({
  line: item.position.start.line,
  actual: all.length,
  max,
});

export const limit = (groups) => (text, max) =>
  groups(tree(text), text).flatMap((all) =>
    all.slice(max, max + 1).map(report(max, all)),
  );
