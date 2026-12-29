Feature: Sections

  Rule: the config sets the most sections

    @local:md/sections/sections
    Scenario: too many sections is reported
      * > cat .eli.yml
        """
        sections: 2
        """
      * > cat many/SKILL.md
        """
        ---
        name: many
        description: Fixture.
        ---
        ## a
        ## b
        ## c
        """
      * > eli many
        """
        many/SKILL.md:7 sections 3 > 2
        """

  Rule: only the headings of depth 2 are sections

    @local:md/sections/depthsections
    Scenario: headings of depth 3 and 4 are not counted
      * > cat .eli.yml
        """
        sections: 1
        """
      * > cat deep/SKILL.md
        """
        ---
        name: deep
        description: Fixture.
        ---
        ## a
        ### b
        #### c
        """
      * > eli deep

  Rule: a section count at the limit is no finding

    @local:md/sections/limitsections
    Scenario: exactly the limit of sections gives no sections line
      * > cat .eli.yml
        """
        sections: 2
        """
      * > cat two/SKILL.md
        """
        ---
        name: two
        description: Fixture.
        ---
        ## a
        ## b
        """
      * > eli two

  Rule: a limit of 0 allows no section

    @local:md/sections/zerosections
    Scenario: a limit of 0 reports the first section
      * > cat .eli.yml
        """
        sections: 0
        """
      * > cat zero/SKILL.md
        """
        ---
        name: zero
        description: Fixture.
        ---
        ## a
        """
      * > eli zero
        """
        zero/SKILL.md:5 sections 1 > 0
        """
