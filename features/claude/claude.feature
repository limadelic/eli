Feature: Claude

  Rule: a CLAUDE.md is read as an md

    Scenario: a CLAUDE.md obeys the md rules
      * > touch moon/CLAUDE.md
        """
        # Moon

        * See [notes](pluto.md).
        """
      * > eli moon
        """
        moon/CLAUDE.md:3 bullet * > -
        moon/CLAUDE.md:3 link pluto.md does not exist
        """

    Scenario: a CLAUDE.md that opens with a rule pair is read in full
      * > touch moon/CLAUDE.md
        """
        ---
        * See [notes](pluto.md).
        ---
        """
      * > eli moon
        """
        moon/CLAUDE.md:2 bullet * > -
        moon/CLAUDE.md:2 link pluto.md does not exist
        """
