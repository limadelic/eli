import { blank, frontmatter } from "./frontmatter.js";
import { links } from "./links.js";
import { rules } from "./rules/index.js";
import { localrules } from "./rules/local/index.js";
import { numbered } from "./rules/local/numbered.js";
import { listed } from "./rules/local/section.js";
import { skills } from "./skills.js";

const fire =
  (text) =>
  ({ id, check, max }) =>
    check(text, max).map((hit) => ({ id, ...hit }));

const unbom = (raw) => raw.replace(/^\uFEFF/, "");

const lf = (raw) => unbom(raw).replace(/\r\n/g, "\n");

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

const bullets = (text, lines) =>
  rules.bullet
    .check(text, rules.bullet.value)
    .filter(({ line }) => lines.has(line))
    .map((hit) => ({ id: "bullet", ...hit }));

const local = (raw) => {
  const text = unbom(raw);
  return [...rulehits(text), ...bullets(text, listedlines(text))];
};

export const scans = (active) => ({ skill: skill(active), local });
