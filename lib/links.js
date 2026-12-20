import { existsSync as exists } from "node:fs";
import { dirname, resolve } from "node:path";
import { unescape } from "node:querystring";
import { remark } from "remark";

const kids = (node) => [node.children].flat().filter(Boolean);

const all = (node) => [node, ...kids(node).flatMap(all)];

const linked = (node) => ["link", "definition"].includes(node.type);

const bare = (url) => url.replace(/[#?].*$/, "");

const skip = /^$|^[a-z][a-z0-9+.-]*:|^[/~]/i;

const report = (node, text) => ({
  message: `${text} does not exist`,
  id: "link",
  line: node.position.start.line,
});

const dead = (file) => (node) =>
  [bare(node.url)]
    .filter((text) => !skip.test(text))
    .filter((text) => !exists(resolve(dirname(file), unescape(text))))
    .map((text) => report(node, text));

export const links = (text, file) =>
  all(remark().parse(text)).filter(linked).flatMap(dead(file));
