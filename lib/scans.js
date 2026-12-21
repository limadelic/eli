import { blank, frontmatter } from "./frontmatter.js";
import { blocks } from "./blocks.js";
import { forked } from "./profile.js";
import { links } from "./links.js";
import { bullets } from "./bullets.js";
import { tree } from "./md.js";
import { check, hits } from "./rules/bullet.js";
import { localrules } from "./rules/local/index.js";
import { number } from "./rules/local/numbered.js";
import { listed, read, within } from "./rules/local/section.js";
import { skills } from "./skills.js";

const fire =
  (text, kind) =>
  ({ id, check, max }) =>
    check(text, max, kind).map((hit) => ({ id, ...hit }));

const unbom = (raw) => raw.replace(/^\uFEFF/, "");

const lf = (raw) => unbom(raw).replace(/\r\n/g, "\n");

const marks = (text, marker) =>
  hits(text, marker, bullets(tree(text).children)).map((hit) => ({
    id: "bullet",
    ...hit,
  }));

const has = (value) => value !== undefined;

const parts = {
  frontmatter: (row, text, file) => frontmatter(text, file, row),
  skills: (row, text, file) => skills(text, file),
  link: (row, text, file) => links(blank(text), file),
};

const checks = (row, text, file) =>
  Object.keys(parts)
    .filter((id) => has(row[id]))
    .flatMap((id) => parts[id](row, text, file));

const judge = (row, active, text, file) => [
  ...active.filter(({ id }) => has(row[id])).flatMap(fire(blank(text))),
  ...checks(row, text, file),
];

const scan = (row, active) => (raw, file) => judge(row, active, lf(raw), file);

const rulehits = (text, kind) =>
  Object.entries(localrules).flatMap(([id, rule]) =>
    fire(text, kind)({ id, ...rule }),
  );

const marked = (text) => (row) =>
  check(text, blocks.local.bullet.marker)
    .filter(({ line }) => line === row.line)
    .map((hit) => ({ id: "bullet", ...hit }));

const rows = (text) =>
  listed(read(text))
    .filter((row) => within(blocks.local.bullet, row.owner))
    .flatMap(marked(text));

const local = (kind) => (raw) => {
  const text = unbom(raw);
  return [...rulehits(text, kind), ...rows(text)];
};

const sized = (actual, { line }, max) => ({ id: "size", line, actual, max });

const size = (text, max) => {
  const rows = number(text);
  return rows.slice(max, max + 1).map((row) => sized(rows.length, row, max));
};

const claudes = {
  link: links,
  bullet: (text, file, marker) => marks(text, marker),
  size: (text, file, max) => size(text, max),
};

const row = (id) => blocks.claude[id];

const run = (text, file) => (id) => claudes[id](text, file, row(id));

const here = (id) => has(row(id));

const claude = (raw, file) =>
  Object.keys(claudes)
    .filter(here)
    .flatMap(run(lf(raw), file));

const bound = (active) => ({
  skill: scan(blocks.skill, active),
  agent: scan(blocks.agent, active),
});

const pick = { core: local("core"), fork: local("fork") };
const kinds = { ...pick, local: (raw, file) => pick[forked(file)](raw, file) };

export const scans = (active) => ({ ...bound(active), ...kinds, claude });
