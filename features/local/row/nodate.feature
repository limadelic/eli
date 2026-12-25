Feature: Nodate

  Rule: what a local must pass

    Scenario: a ruling with a date is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: shipped 2026-12-08
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date
        """

  Rule: local/nodate

    Scenario: a month and day hit
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: asked Dec 8
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nodate has a date
        """

    Scenario: clean lines are clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: decide later
        - saturn: march on
        - comet: release 1.2.3
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a date after a Unicode line separator hits
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say<U+2028>it on 12 dec
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nodate has a date
        """
