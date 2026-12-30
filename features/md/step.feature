Feature: Step

  Rule: the config sets the most characters in a step

    @local:md/step/step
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

    @local:md/step/tables
    Scenario: a table counts its cells joined by one space
      * > cat .eli.yml
        """
        step: 20
        """
      * > cat mars/SKILL.md
        """
        ---
        name: mars
        description: Fixture.
        ---
        ## a
        | mars | moon |
        | --- | --- |
        | sol | aaaaaaa |
        """
      * > cat moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        ## a
        - sol

          | moon | aaaaaaaaaaa |
          | --- | --- |
        """
      * > eli mars moon
        """
        mars/SKILL.md:6 step 21 > 20, cut 1
        """

  Rule: a step has 255 characters by default

    @local:md/step/stepdefault
    Scenario: a skill step of 256 characters is reported
      * > eli long
        """
        long/SKILL.md:6 step 256 > 255, cut 1
        """
