import { names, pooled } from "./pool.js";

const builtin = {
  solo: {
    claude: "CLAUDE.md",
    skill: ".claude/skills/{name}/SKILL.md",
    agent: ".claude/agents/{name}.md",
  },
};

export const patterns = (stack) => Object.assign({}, builtin, pooled(stack));

export const known = (stack) => [...Object.keys(builtin), ...names(stack)];

export const sorted = (stack) => Object.keys(patterns(stack)).sort().join(", ");
