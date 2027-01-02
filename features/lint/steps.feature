Feature: Steps

  Steps checks the steps of a section: how many, and how many characters each has. A table counts its cells joined by one space.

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

    @local:threesteps
    Scenario: a section at the limit is silent
      * > cat .eli.yml
        """
        steps: 3
        """
      * > cat three/SKILL.md
        """
        ---
        name: three
        description: Fixture.
        ---
        ## a
        One.

        Two.

        Three.
        """
      * > eli three

    @local:threesteps
    Scenario: bullets, a paragraph, a table and a code block count as steps
      * > cat .eli.yml
        """
        steps: 3
        """
      * > cat mixed/SKILL.md
        """
        ---
        name: mixed
        description: Fixture.
        ---
        ## a
        - one
        - two

        Three.

        | a | b |
        | - | - |

        ```
        code
        ```
        """
      * > eli mixed
        """
        mixed/SKILL.md:11 steps 5 > 3, cut 2 or split the section
        """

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

    @local:tables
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

    @local:stepdefault
    Scenario: a skill step over the limit of characters is reported
      * > cut -c 1-60 long/SKILL.md
        """
        ---
        name: long
        description: Fixture.
        ---
        ## a
        aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
        """


      * > eli long
        """
        long/SKILL.md:6 step 256 > 255, cut 1
        """
