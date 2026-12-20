import { blank, frontmatter } from "./frontmatter.js";
import { links } from "./links.js";
import { bullets } from "./bullets.js";
import { tree } from "./md.js";
import { hits } from "./rules/bullet.js";
import { rules } from "./rules/index.js";
import { localrules } from "./rules/local/index.js";
import { number, numbered } from "./rules/local/numbered.js";
import { listed } from "./rules/local/section.js";
import { skills } from "./skills.js";

const fire =
  (text) =>
  ({ id, check, max }) =>
    check(text, max).map((hit) => ({ id, ...hit }));

const unbom = (raw) => raw.replace(/^\uFEFF/, "");

const lf = (raw) => unbom(raw).replace(/\r\n/g, "\n");

const marks = (text) =>
  hits(text, "-", bullets(tree(text).children)).map((hit) => ({
    id: "bullet",
    ...hit,
  }));

const checks = (text, file) => [
  ...frontmatter(text, file),
  ...skills(text, file),
  ...links(blank(text), file),
];

const judge = (active, text, file) => [
  ...active.flatMap(fire(blank(text))),
  ...checks(text, file),
];

const skill = (active) => (raw, file) => judge(active, lf(raw), file);

const rulehits = (text) =>
  Object.entries(localrules).flatMap(([id, rule]) =>
    fire(text)({ id, ...rule }),
  );

const listedlines = (text) =>
  new Set(listed(numbered(text)).map(({ line }) => line));

const rows = (text, lines) =>
  rules.bullet
    .check(text, rules.bullet.value)
    .filter(({ line }) => lines.has(line))
    .map((hit) => ({ id: "bullet", ...hit }));

const local = (raw) => {
  const text = unbom(raw);
  return [...rulehits(text), ...rows(text, listedlines(text))];
};

const max = 200;

const sized = (actual, { line }) => ({ id: "size", line, actual, max });

const size = (text) => {
  const rows = number(text);
  return rows.slice(max, max + 1).map((row) => sized(rows.length, row));
};

const claude = (raw, file) => {
  const text = blank(lf(raw));
  return [...links(text, file), ...marks(text), ...size(text)];
};

export const scans = (active) => ({ skill: skill(active), local, claude });
