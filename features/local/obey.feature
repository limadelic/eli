Feature: Obey

  Rule: a local obeys the md rules

    @local:star
    Scenario: a star bullet in a local is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        * moon: main lane
        - mars: second lane
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet * must be -
        """
