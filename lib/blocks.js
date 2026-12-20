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
    step: { id: "local/linelen", todo: 200, rules: 200 },
    bullet: { todo: "-", rules: "-" },
  },
  skill,
  agent: { ...skill, skills: true },
};
