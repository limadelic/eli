@todo
Feature: Agent

  Rule: which files are linted

    Scenario: an agent is linted and an other md file beside it is skipped
      * > touch .eli.yml
        """
        """
      * > touch agents/x.md
        """
        ---
        description: Fixture.
        ---
        """
      * > touch notes/x.md
        """
        """
      * > eli .
        """
        agents/x.md:1 name missing
        """

    Scenario: an agent is linted from its own folder
      * > touch agents/mars.md
        """
        ---
        description: Fixture.
        ---
        """
      * > cd agents
      * > eli mars.md
        """
        mars.md:1 name missing
        """

    Scenario: an agent checks its skills from its own folder
      * > touch moon/.claude/agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        skills:
          - pluto
        ---
        """
      * > cd moon/.claude/agents
      * > eli mars.md
        """
        mars.md:5 skills pluto does not exist
        """

    Scenario: a folder with an md name is skipped
      * > touch agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        ---
        """
      * > touch agents/pluto.md/notes.txt
        """
        """
      * > eli agents
        """
        """

  Rule: the skills of an agent exist

    Scenario: a skill that does not exist fails
      * > touch mars/.claude/skills/sol/SKILL.md
        """
        ---
        name: sol
        description: Fixture.
        ---
        """
      * > touch mars/.claude/agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        skills:
          - pluto
          - sol
        ---
        """
      * > eli mars
        """
        mars/.claude/agents/mars.md:5 skills pluto does not exist
        """

    Scenario: a skill beside the agent, above it or in home is clean
      * > touch venus/SKILL.md
        """
        ---
        name: venus
        description: Fixture.
        ---
        """
      * > touch nest/.claude/skills/pluto/SKILL.md
        """
        ---
        name: pluto
        description: Fixture.
        ---
        """
      * > touch nest/deep/.claude/skills/sol/SKILL.md
        """
        ---
        name: sol
        description: Fixture.
        ---
        """
      * > touch nest/deep/.claude/agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        skills:
          - sol
          - pluto
          - venus
        ---
        """
      * > eli nest
        """
        """

    Scenario: the skills of a skill are not checked
      * > touch mars/SKILL.md
        """
        ---
        name: mars
        description: Fixture.
        skills:
          - pluto
        ---
        """
      * > eli mars
        """
        """

    Scenario: a SKILL.md in an agents folder is a skill
      * > touch moon/.claude/agents/SKILL.md
        """
        ---
        name: agents
        description: Fixture.
        skills:
          - pluto
        ---
        """
      * > cd moon/.claude/agents
      * > eli SKILL.md
        """
        """
