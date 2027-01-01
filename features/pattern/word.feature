Feature: Pattern word

  Rule: a pattern name as the first word runs the pattern

    @local:solomoon
    Scenario: eli solo checks a folder
      * > cat moon/CLAUDE.md
        """
        # Moon
        """
      * > eli solo moon
        """
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        """

  Rule: a local in another word's slot takes its rules from its name

    @local:duoslot
    Scenario: a fork named local in another word's slot gets the fork rules
      * > eli duo moon
        """
        moon/CLAUDE.local.moon.md:1 local/shape a fork has no "## Riley"
        """

    @local:duocore
    Scenario: a core named local in another word's slot gets the core rules
      * > cat moon/L-moon.md
        """
        # moon

        ## Rules
        - moon: Fixture.
        """
      * > eli duo moon
