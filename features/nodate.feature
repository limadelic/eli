Feature: Nodate

  Rule: local/nodate

    Scenario: an ISO date hits
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: shipped 2026-12-08
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nodate has a date
        """
      * exit 1

    Scenario: a month and day hit
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: asked Dec 8
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nodate has a date
        """
      * exit 1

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
        # Lanes

        - dude: decide later
        - walter: march on
        - donny: release 1.2.3
        """
      * > eli CLAUDE.local.md
        """
        """
