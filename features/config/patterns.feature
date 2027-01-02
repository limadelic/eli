Feature: Config patterns

  A pattern is a word of your own that checks a set of files, such as eli duo moon. The nearest config wins, and a bad patterns block reports each finding.

  Rule: the patterns of a config are read by a pattern command

    @local:claudeapply
    Scenario: a pattern from the config names its path, and the CLAUDE.md keeps its own finding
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

  Rule: patterns merge per name, the nearest config wins

    @local:patternmerge
    Scenario: the nearest pattern hides the one above it
      * > cat .eli.yml
        """
        patterns:
          duo:
            claude: CLAUDE.md
            skill: .claude/skills/{name}/SKILL.md
        """
      * > cat proj/.eli.yml
        """
        patterns:
          duo:
            claude: NOTES.md
        """
      * > cat proj/moon/CLAUDE.md
        """
        # Moon
        """
      * > cd proj
      * > eli duo moon
        """
        moon duo/claude has no file NOTES.md
        """

  Rule: a bad patterns block names every finding in one real command

    @local:patternbad
    Scenario: a config with bad patterns names each finding
      * > cat .eli.yml
        """
        patterns:
          duo:
            bogus: CLAUDE.md
            claude: 3
            local: CLAUDE.local.md
          skill:
            claude: CLAUDE.md
          nope: 3
        """
      * > eli duo moon
        """
        .eli.yml patterns: duo unknown file "bogus", use agent, claude, local or skill
        .eli.yml patterns: duo.claude is not a path
        .eli.yml patterns: duo.local must have {name} one time
        .eli.yml patterns: skill is a command word
        .eli.yml patterns: nope is not a map
        """
