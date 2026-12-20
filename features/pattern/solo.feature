Feature: Solo

  Background:
    * > touch .eli.yml
      """
      patterns:
        solo:
          claude: CLAUDE.md
          skill: .claude/skills/{name}/SKILL.md
          agent: .claude/agents/{name}.md
      """

  Rule: a solo has a CLAUDE.md, a skill and an agent of its name

    Scenario: a solo with all its files is clean
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > touch moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > touch moon/.claude/agents/moon.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > eli --pattern solo moon
        """
        """

    Scenario: each missing file of a solo is reported in pattern order
      * > touch moon/.claude/agents/moon.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > eli --pattern solo moon/
        """
        moon/ solo/claude has no file CLAUDE.md
        moon/ solo/skill has no file .claude/skills/moon/SKILL.md
        """

  Rule: a wrong pattern call is a usage error

    Scenario Outline: a wrong pattern call is refused
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > eli <args>
        """
        <line>
        """

      Examples:
        | args                                | line                                           |
        | --pattern                           | usage: --pattern needs a value, use solo       |
        | --pattern nope moon                 | usage: unknown pattern "nope", use solo        |
        | --pattern solo moon/CLAUDE.md       | usage: moon/CLAUDE.md is not a folder          |
        | --pattern solo --profile local moon | usage: --pattern cannot be used with --profile |
        | --pattern solo --rules local        | usage: --pattern cannot be used with --rules   |
