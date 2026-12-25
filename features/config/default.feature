@todo
Feature: Default

  Background:
    * > touch short/SKILL.md
      """
      ---
      name: short
      description: Fixture.
      ---
      """

  Rule: readme sample

    Scenario: the README config sample loads clean
      * > sample .eli.yml from the README
      * > eli short
        """
        """

  Rule: branches is a known key

    Scenario: branches in a config does not disturb a lint
      * > touch .eli.yml
        """
        branches: [mars]
        """
      * > eli short
        """
        """

    Scenario: global in a config does not disturb a lint
      * > touch .eli.yml
        """
        branches: [mars]
        global: { bullets: { max: 9 } }
        """
      * > eli short
        """
        """

  Rule: defaults

    Scenario: the defaults are 7 sections, 7 steps, 255 chars and a dash
      * > touch .eli.yml
        """
        """
      * > touch sections/SKILL.md
        """
        ---
        name: sections
        description: Fixture.
        ---
        ## a

        ## b

        ## c

        ## d

        ## e

        ## f

        ## g

        ## h
        """
      * > touch steps/SKILL.md
        """
        ---
        name: steps
        description: Fixture.
        ---
        ## a

        One.

        Two.

        Three.

        Four.

        Five.

        Six.

        Seven.

        Eight.
        """
      * > touch step/SKILL.md
        """
        ---
        name: step
        description: Fixture.
        ---
        ## a

        aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
        """
      * > touch bullet/SKILL.md
        """
        ---
        name: bullet
        description: Fixture.
        ---
        ## a

        * one
        """
      * > eli .
        """
        bullet/SKILL.md:7 bullet * > -
        sections/SKILL.md:19 sections 8 > 7
        step/SKILL.md:7 step 256 > 255
        steps/SKILL.md:21 steps 8 > 7
        """
