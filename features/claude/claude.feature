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

    @gem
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

    @gem
    Scenario: a CLAUDE.md that is missing is named
      * > eli sol/CLAUDE.md
        """
        no file sol/CLAUDE.md
        """

    @gem
    Scenario: two CLAUDE.md files are read in order
      * > touch moon/CLAUDE.md
        """
        * mars
        """
      * > touch sol/CLAUDE.md
        """
        + sol
        """
      * > eli moon/CLAUDE.md sol/CLAUDE.md
        """
        moon/CLAUDE.md:1 bullet * > -
        sol/CLAUDE.md:1 bullet + > -
        """

    @gem
    Scenario: an unknown config key is named and the CLAUDE.md is still read
      * > touch .eli.yml
        """
        foo: 1
        """
      * > touch CLAUDE.md
        """
        * one
        """
      * > eli CLAUDE.md
        """
        .eli.yml unknown rule foo
        CLAUDE.md:1 bullet * > -
        """

    @gem
    Scenario: a bad config value stops the CLAUDE.md lint
      * > touch .eli.yml
        """
        bullet: x
        """
      * > touch sol/CLAUDE.md
        """
        - one
        """
      * > eli sol/CLAUDE.md
        """
        .eli.yml bullet: invalid value "x"
        """

    @gem
    Scenario: two CLAUDE.md files are sorted by path as node sorts them
      * > touch Moon/CLAUDE.md
        """
        * mars
        """
      * > touch mars/CLAUDE.md
        """
        * sol
        """
      * > eli Moon/CLAUDE.md mars/CLAUDE.md
        """
        mars/CLAUDE.md:1 bullet * > -
        Moon/CLAUDE.md:1 bullet * > -
        """

    @gem
    Scenario: a CLAUDE.md given twice is sorted by line and rule as node sorts it
      * > touch CLAUDE.md
        """
        * a [x](mars.md)
        """
      * > eli CLAUDE.md CLAUDE.md
        """
        CLAUDE.md:1 bullet * > -
        CLAUDE.md:1 bullet * > -
        CLAUDE.md:1 link mars.md does not exist
        CLAUDE.md:1 link mars.md does not exist
        """

    @gem
    Scenario: a CLAUDE.md that is a link to a file is read
      * > touch sol/CLAUDE.md
        """
        * sol
        """
      * > ln -s sol/CLAUDE.md CLAUDE.md
      * > eli CLAUDE.md sol/CLAUDE.md
        """
        CLAUDE.md:1 bullet * > -
        sol/CLAUDE.md:1 bullet * > -
        """

    @gem
    Scenario: a folder with a link to a folder and a loop is read as node reads it
      * > touch moon/CLAUDE.md
        """
        * mars
        """
      * > touch sol/CLAUDE.md
        """
        * sol
        """
      * > ln -s ../sol moon/sol
      * > ln -s . moon/moon
      * > eli moon
        """
        moon/CLAUDE.md:1 bullet * > -
        moon/sol/CLAUDE.md:1 bullet * > -
        """
