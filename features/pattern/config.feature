@todo
Feature: Pattern config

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
