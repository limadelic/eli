Feature: Nodate

  Rule: local/nodate

    Scenario: a month and day hit
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: asked Dec 8
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nodate has a date
        """

    Scenario: a dated line above the first heading is clean
      * > touch CLAUDE.local.md
        """
        - dude: shipped 2026-12-08
        # Lanes
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: clean lines are clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: decide later
        - walter: march on
        - donny: release 1.2.3
        """
      * > eli CLAUDE.local.md
        """
        """
