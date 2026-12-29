Feature: Nodate

  Rule: a ruling has no date

    @local:local/row/rows/dates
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
