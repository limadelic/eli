Feature: Frontmatter

  Rule: name and description

    Scenario: a long name fails
      * > touch .eli.yml
        """
        """
      * > touch wide/SKILL.md
        """
        ---
        name: nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn
        description: Fixture.
        ---
        """
      * > eli wide
        """
        wide/SKILL.md:2 name 71 > 64
        """

    Scenario: a long description fails
      * > touch .eli.yml
        """
        """
      * > touch wide/SKILL.md
        """
        ---
        name: wide
        description: dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
        ---
        """
      * > eli wide
        """
        wide/SKILL.md:3 description 1100 > 1024
        """


    Scenario: a file with no name and no description fails
      * > touch .eli.yml
        """
        """
      * > touch wide/SKILL.md
        """
        """
      * > eli wide
        """
        wide/SKILL.md:1 description missing
        wide/SKILL.md:1 name missing
        """
