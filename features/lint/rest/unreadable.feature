Feature: Unreadable

  Rule: a file that cannot be read is named

    @local:mars @mode:SKILL.md:000
    Scenario: a skill that cannot be read is named and the rest is linted
      * > eli solo moon
        """
        moon/.claude/skills/moon/SKILL.md cannot be read, check its permissions
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """

    @local:mars
    Scenario: a file that is not UTF-8 is named
      * > eli solo moon
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """
      * > eli moon/.claude/skills/moon/SKILL.md
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        """

    @local:mars @mode:.claude:000 @mode:locked:000 @mode:nox:644
    Scenario: a locked folder is named one time
      * > eli solo moon
        """
        moon/.claude cannot be read, check its permissions
        moon/CLAUDE.md:3 bullet * must be -
        """
      * > eli .
        """
        locked cannot be read, check its permissions
        moon/.claude cannot be read, check its permissions
        nox cannot be read, check its permissions
        CLAUDE.md:3 bullet * must be -
        moon/CLAUDE.md:3 bullet * must be -
        """

    @local:mars @mode:.claude:311
    Scenario: a folder that can be entered but not listed is still linted
      * > eli solo moon
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """

    @local:mars @mode:nox:644
    Scenario: a locked folder for local is named
      * > eli local .
        """
        nox cannot be read, check its permissions
        """

    @local:marks
    Scenario: a file that is UTF-16 BE is named
      * > eli moon/.claude/skills/moon/SKILL.md
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        """

    @local:marks
    Scenario: a file with a mark in the middle is read
      * > eli moon/.claude/skills/sun/SKILL.md
        """
        moon/.claude/skills/sun/SKILL.md:1 description missing
        moon/.claude/skills/sun/SKILL.md:1 name missing
        """
