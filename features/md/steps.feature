Feature: Steps

  Rule: the config sets the most steps in a section

    @local:steps
    Scenario: too many steps is reported
      * > cat .eli.yml
        """
        steps: 2
        """
      * > cat few/SKILL.md
        """
        ---
        name: few
        description: Fixture.
        ---
        ## a
        One.

        Two.

        Three.
        """
      * > eli few
        """
        few/SKILL.md:10 steps 3 > 2, cut 1 or split the section
        """
