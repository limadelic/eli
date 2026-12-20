Feature: Obey

  Rule: a local obeys the md rules

    Scenario: a local obeys the md rules
      * > touch CLAUDE.local.md
        """
        ## Rules

        * moon: main lane
        - mars: second lane
        """
      * > eli local
        """
        CLAUDE.local.md:3 bullet * > -
        """
