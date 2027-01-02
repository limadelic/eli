Feature: Sections

  Sections counts the ## headings of a file against the limit in the .eli.yml, the config of eli. Other headings, such as ###, do not count.

  Rule: the config sets the most sections

    @local:sections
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
        many/SKILL.md:7 sections 3 > 2, cut or merge 1
        """

  Rule: a section count at the limit is silent

    @local:limitsections
    Scenario: exactly the limit of sections is silent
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

  Rule: only the ## headings are sections

    @local:depthsections
    Scenario: the ### and #### headings are not counted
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

  Rule: a limit of 0 allows no section

    @local:zerosections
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
        zero/SKILL.md:5 sections 1 > 0, cut or merge 1
        """
