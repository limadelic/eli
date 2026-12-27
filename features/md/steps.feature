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

    @local:threesteps
    Scenario: a section at the limit gives no steps line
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
        """
        """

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
