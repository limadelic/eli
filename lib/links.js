import { existsSync as exists } from "node:fs";
import { dirname, join } from "node:path";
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
    .filter((text) => !exists(join(dirname(file), unescape(text))))
    .map((text) => report(node, text));

const footnote = (node) => /^\^/.test(node.label);

const plain = (node) => !footnote(node);

const at = (node) => (hit) => ({ ...hit, line: node.position.start.line });

const notes = (file) => (node) => links(node.url, file).map(at(node));

const found = (file) => (nodes) => [
  ...nodes.filter(plain).flatMap(dead(file)),
  ...nodes.filter(footnote).flatMap(notes(file)),
];

export const links = (text, file) =>
  found(file)(all(remark().parse(text)).filter(linked));
