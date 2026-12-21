import { remark } from "remark";

export const tree = (text) => remark().parse(text);

const kids = (node) => [node.children].flat().filter(Boolean);

export const all = (node) => [node, ...kids(node).flatMap(all)];
