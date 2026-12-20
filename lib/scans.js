import { blank, frontmatter } from "./frontmatter.js";
import { links } from "./links.js";
import { localrules } from "./rules/local/index.js";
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

const local = (raw) =>
  Object.entries(localrules).flatMap(([id, rule]) =>
    fire(unbom(raw))({ id, ...rule }),
  );

export const scans = (active) => ({ skill: skill(active), local });
