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
