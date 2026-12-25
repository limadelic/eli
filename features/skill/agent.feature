@todo
Feature: Agent

  Rule: the skills of an agent exist

    @local:agentskills
    Scenario: a skill that does not exist is reported
      * > cat mars/.claude/agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        skills:
          - pluto
          - sol
        ---
        """
      * > cat mars/.claude/skills/sol/SKILL.md
        """
        ---
        name: sol
        description: Fixture.
        ---
        """
      * > eli mars
        """
        mars/.claude/agents/mars.md:5 skills pluto does not exist
        """
