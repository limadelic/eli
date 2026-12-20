const skill = {
  frontmatter: { description: 1024 },
  name: { skill: 64, agent: 256 },
  sections: true,
  steps: true,
  step: true,
  bullet: true,
  link: true,
};

export const blocks = {
  claude: { link: true, bullet: "-", size: 200 },
  local: {
    steps: { id: "local/cap", todo: 10, rules: 50 },
    step: { id: "local/linelen", max: 200, in: ["todo", "rules"] },
    bullet: { marker: "-", in: ["todo", "rules"] },
  },
  skill,
  agent: { ...skill, skills: true },
};
