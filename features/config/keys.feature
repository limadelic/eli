Feature: Config keys

  Keys checks the keys of a config: a known key is silent, and an unknown key is reported on its line while the rest is still checked.

  Rule: a known key in .eli.yml is not reported

    @local:readme
    Scenario: branches in .eli.yml is a known key
      * > cat .eli.yml
        """
        branches: [mars, moon]
        """
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 bullet * must be -
        """

  Rule: the known keys branches and global are not reported

    @local:claudeknown
    Scenario: branches and global in a config are known and the bullet is shown
      * > cat .eli.yml
        """
        branches: [mars]
        global:
          bullets:
            max: 9
        """
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 bullet * must be -
        """

  Rule: an unknown key is reported and the CLAUDE.md is checked

    @local:claudeunknown
    Scenario: an unknown key is reported and the bullet is shown
      * > cat .eli.yml
        """
        foo: 1
        """
      * > eli CLAUDE.md
        """
        .eli.yml unknown key foo
        CLAUDE.md:1 bullet * must be -
        """

  Rule: an unknown key is reported once and the rest is checked

    @local:unknownrule
    Scenario: an unknown key is reported once and the rest is checked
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
    Scenario: an unknown local section is reported and the rest is checked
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
