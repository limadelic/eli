Feature: Nodate

  Rule: a ruling has no date

    @local:numdate
    Scenario: a ruling with a numbered date is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: shipped 8/12/2026
        - mars: shipped 08.12.2026
        - saturn: release 12/08
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date, cut it
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nodate has a date, cut it
        """

    @local:dates
    Scenario: a ruling with a date is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: shipped 2026-12-08
        - mars: asked Dec 8
        - saturn: release 1.2.3
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date, cut it
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nodate has a date, cut it
        """

    @local:starnodate
    Scenario: a star row with a date without a year is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        * sol: on 12 dec
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet * must be -
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date, cut it
        """
