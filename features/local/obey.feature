Feature: Obey

  Rule: a local obeys the md rules

    @local:local/lines/star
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

    @local:local/lines/numbered
    Scenario: a numbered bullet in todo is reported
      * > cat CLAUDE.local.md
        """
        ## Todo

        1. mars: moon
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet 1. must be -
        """
