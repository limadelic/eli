Feature: Unknown

  Rule: an unknown rule is named once and the rest is still linted

    @local:cli/config/unknownrule
    Scenario: an unknown rule is named once and the rest is linted
      * > cat .eli.yml
        """
        colour: red
        """
      * > eli local CLAUDE.local.md
        """
        .eli.yml unknown rule colour
        CLAUDE.local.md:3 bullet * must be -
        """
      * > eli CLAUDE.local.md
        """
        .eli.yml unknown rule colour
        CLAUDE.local.md:3 bullet * must be -
        """
      * > eli solo moon
        """
        .eli.yml unknown rule colour
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """
      * > eli pr
        """
        .eli.yml unknown rule colour
        pr/repo is not a git repo
        """
