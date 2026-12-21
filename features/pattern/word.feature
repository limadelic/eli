Feature: Pattern word

  Rule: a pattern name as the first word runs the pattern

    Scenario: eli solo checks a folder
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > eli solo moon
        """
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        """

    Scenario: a pattern word needs a folder
      * > eli solo
        """
        usage: solo needs a folder
        """

    Scenario: a path that looks like a pattern is linted
      * > touch fork/CLAUDE.local.md
        """
        ## Rules
        - moon: shipped 2026-12-08
        """
      * > eli ./fork
        """
        ./fork/CLAUDE.local.md:2 local/nodate has a date
        """

    Scenario: an unknown first word is a path with no hint
      * > eli bogus 2>&1 | paste -s - | grep -x "no file bogus"
        """
        no file bogus
        """
