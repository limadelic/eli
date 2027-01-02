Feature: Default

  Rule: with no config, a skill has 7 sections, 7 steps and a dash

    @local:defaults
    Scenario: a skill over the defaults is reported
      * > cat bullet/SKILL.md
        """
        ---
        name: bullet
        description: Fixture.
        ---
        ## a

        * one
        """
      * > cat sections/SKILL.md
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
      * > cat steps/SKILL.md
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
      * > eli .
        """
        bullet/SKILL.md:7 bullet * must be -
        sections/SKILL.md:19 sections 8 > 7, cut or merge 1
        steps/SKILL.md:21 steps 8 > 7, cut 1 or split the section
        """
