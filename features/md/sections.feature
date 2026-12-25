@todo
Feature: Sections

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
        many/SKILL.md:7 sections 3 > 2
        """
