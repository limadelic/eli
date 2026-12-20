import { homedir } from "node:os";
import { basename, dirname, join, resolve } from "node:path";
import { isScalar as scalar, isSeq as seq, parseDocument as parse } from "yaml";
import { ancestors, real } from "./files.js";

const head = /^---\n([\s\S]*?)\n---(?=\n|$)/;

const agent = /(^|\/)\.claude\/agents\/[^/]+$/;

const direct = (file) =>
  [agent.test(resolve(file)), basename(file) !== "SKILL.md"].every(Boolean);

const str = (node) =>
  [node].filter(scalar).filter((hit) => typeof hit.value === "string");

const item = (node) => ({ name: node.value, at: node.range[0] });

const piece = (node) => (name) => ({ name: name.trim(), at: node.range[0] });

const commas = (node) => node.value.split(",").map(piece(node));

const items = (node) => [node].filter(seq).flatMap((hit) => hit.items);

const listed = (node) => items(node).flatMap(str).map(item);

const names = (node) => [...listed(node), ...str(node).flatMap(commas)];

const frame = (text) => [text.match(head)].filter(Boolean);

const parsed = (text) =>
  frame(text).map(([, raw]) => ({ raw, doc: parse(raw) }));

const sound = ({ doc }) => doc.errors.length === 0;

const plain = ({ name }) =>
  [name.length > 0, !name.includes(":")].every(Boolean);

const skillfile = (name) => join(".claude", "skills", name, "SKILL.md");

const folders = (file) => ancestors(dirname(dirname(dirname(file))));

const paths = (file, name) => [
  ...folders(file).map((dir) => join(dir, skillfile(name))),
  join(homedir(), skillfile(name)),
];

const gone =
  (file) =>
  ({ name }) =>
    !paths(file, name).some(real);

const line = (raw, at) => 1 + raw.slice(0, at).split("\n").length;

const hit = (raw) => (entry) => ({
  id: "skills",
  line: line(raw, entry.at),
  message: `${entry.name} does not exist`,
});

const field = (doc) => doc.get("skills", true);

const pick = (file) => (node) => names(node).filter(plain).filter(gone(file));

const check =
  (file) =>
  ({ raw, doc }) =>
    pick(file)(field(doc)).map(hit(raw));

export const skills = (text, file) =>
  [resolve(file)]
    .filter(direct)
    .flatMap((abs) => parsed(text).filter(sound).flatMap(check(abs)));
