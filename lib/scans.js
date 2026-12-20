import { blank, frontmatter } from "./frontmatter.js";
import { links } from "./links.js";
import { localrules } from "./rules/local/index.js";
import { skills } from "./skills.js";

const fire =
  (text) =>
  ({ id, check, max }) =>
    check(text, max).map((hit) => ({ id, ...hit }));

const lf = (raw) => raw.replace(/^\uFEFF/, "").replace(/\r\n/g, "\n");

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

const local = (text) =>
  Object.entries(localrules).flatMap(([id, rule]) =>
    fire(text)({ id, ...rule }),
  );

export const scans = (active) => ({ skill: skill(active), local });
