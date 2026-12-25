@todo
Feature: Sections

  Rule: sections

    Scenario Outline: the top-level sections key sets the limit
      * > touch .eli.yml
        """
        sections: <config>
        """
      * > touch many/SKILL.md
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
        <output>
        """

      Examples:
        | config    | output                              |
        | 2         | many/SKILL.md:7 sections 3 > 2      |
