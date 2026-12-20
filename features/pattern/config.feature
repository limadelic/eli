Feature: Pattern config

  Rule: patterns merge per name, the nearest config wins

    Background:
      * > touch ~/.eli.yml
        """
        patterns:
          duo:
            claude: CLAUDE.md
            skill: .claude/skills/{name}/SKILL.md
        """
      * > touch .eli.yml
        """
        patterns:
          trio:
            claude: CLAUDE.md
        """
      * > touch moon/CLAUDE.md
        """
        # Moon
        """

    Scenario: a home pattern works next to a project pattern
      * > eli --pattern duo moon
        """
        moon duo/skill has no file .claude/skills/moon/SKILL.md
        """

    Scenario: the unknown pattern hint lists all names
      * > eli --pattern nope moon
        """
        usage: unknown pattern "nope", use duo, solo, trio
        """
