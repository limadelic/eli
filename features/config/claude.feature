Feature: Claude config

  Rule: an unknown key is named and the CLAUDE.md is still linted

    @local:claudeunknown
    Scenario: an unknown key is named and the bullet is shown
      * > cat .eli.yml
        """
        foo: 1
        """
      * > eli CLAUDE.md
        """
        .eli.yml unknown key foo
        CLAUDE.md:1 bullet * must be -
        """

  Rule: a bad value halts, and the CLAUDE.md is not linted

    @local:claudebad
    Scenario: a bad value is named and no bullet is shown
      * > cat .eli.yml
        """
        bullet: x
        """
      * > eli CLAUDE.md
        """
        .eli.yml bullet: invalid value "x"
        """

  Rule: the known keys branches and global are not named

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

  Rule: a config does not change a CLAUDE.md

    @local:claudeapply
    Scenario: bullet, sections, steps and patterns do not change the findings
      * > cat .eli.yml
        """
        sections: 1
        steps: 1
        bullet: "*"
        patterns:
          duo:
            claude: CLAUDE.md
            skill: .claude/skills/{name}/SKILL.md
        """
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet * must be -
        """

  Rule: a known key in .eli.yml is not named

    @local:readme
    Scenario: branches in .eli.yml is a known key
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 bullet * must be -
        """

  Rule: the patterns of a config are read by a pattern command

    @local:claudeapply
    Scenario: a pattern from the config names its path, and the CLAUDE.md keeps its own finding
      * > mkdir -p moon
      * > eli duo moon
        """
        moon duo/claude has no file CLAUDE.md
        moon duo/skill has no file .claude/skills/moon/SKILL.md
        """
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet * must be -
        """

  Rule: the config sample of the README is clean

    @local:sample
    Scenario: the config sample of the README is clean
      * > cat .eli.yml
        """
        branches: [mars, moon]
        """
      * > eli CLAUDE.md
