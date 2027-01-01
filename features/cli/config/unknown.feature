Feature: Unknown

  Rule: an unknown key is named once and the rest is still linted

    @local:unknownrule
    Scenario: an unknown key is named once and the rest is linted
      * > cat .eli.yml
        """
        colour: red
        """
      * > eli local CLAUDE.local.md
        """
        .eli.yml unknown key colour
        CLAUDE.local.md:3 bullet * must be -
        """
      * > eli CLAUDE.local.md
        """
        .eli.yml unknown key colour
        CLAUDE.local.md:3 bullet * must be -
        """
      * > eli solo moon
        """
        .eli.yml unknown key colour
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """
      * > eli pr
        """
        .eli.yml unknown key colour
        pr/repo is not a git repo, run eli in a git repo
        """

    @local:unknownsection
    Scenario: an unknown local section is named and the rest is linted
      * > cat .eli.yml
        """
        local:
          Moon:
            chars: 4
        """
      * > eli local CLAUDE.local.md
        """
        .eli.yml unknown key local.Moon.chars
        CLAUDE.local.md:4 bullet * must be -
        """
