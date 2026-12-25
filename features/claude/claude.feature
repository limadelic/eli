Feature: Claude

  Rule: a CLAUDE.md is read as an md

    @gem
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

    @gem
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

    Scenario: the config does not reach a CLAUDE.md
      * > touch .eli.yml
        """
        sections: 1
        steps: 1
        bullet: "*"
        """
      * > touch moon/CLAUDE.md
        """
        ## a

        - one
        - two

        ## b
        """
      * > eli moon
        """
        """

    @gem
    Scenario: a CLAUDE.md is read as one from its own folder
      * > touch moon/CLAUDE.md
        """
        * one
        """
      * > cd moon
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 bullet * > -
        """
