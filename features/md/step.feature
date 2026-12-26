Feature: Step

  Rule: the config sets the most characters in a step

    @local:step
    Scenario: a long step is reported
      * > cat .eli.yml
        """
        step: 20
        """
      * > cat long/SKILL.md
        """
        ---
        name: long
        description: Fixture.
        ---
        ## a
        aaaaaaaaaa
        bbbbbbbbbbbbbbb
        """
      * > eli long
        """
        long/SKILL.md:6 step 26 > 20, cut 6
        """
