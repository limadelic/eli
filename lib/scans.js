import { blank, frontmatter } from "./frontmatter.js";
import { localrules } from "./rules/local/index.js";
import { skills } from "./skills.js";

const fire =
  (text) =>
  ({ id, check, max }) =>
    check(text, max).map((hit) => ({ id, ...hit }));

const skill = (active) => (text, file) => [
  ...active.flatMap(fire(blank(text))),
  ...frontmatter(text, file),
  ...skills(text, file),
];

const local = (text) =>
  Object.entries(localrules).flatMap(([id, rule]) =>
    fire(text)({ id, ...rule }),
  );

export const scans = (active) => ({ skill: skill(active), local });
