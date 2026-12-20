Feature: Frontmatter

  Rule: frontmatter is checked on every file

    Scenario: frontmatter that does not parse fails, and the next file is still checked
      * > touch mars/SKILL.md
        """
        ---
        name: [mars
        description: Fixture.
        ---
        """
      * > touch moon/SKILL.md
        """
        ---
        description: Fixture.
        ---
        """
      * > touch pluto/SKILL.md
        """
        ---
        name: *mars
        description: Fixture.
        ---
        """
      * > eli mars moon pluto
        """
        mars/SKILL.md:1 frontmatter does not parse
        moon/SKILL.md:1 name missing
        pluto/SKILL.md:1 frontmatter does not parse
        """

    Scenario: frontmatter with windows line ends is read
      * > touch moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > unix2dos moon/SKILL.md
      * > eli moon
        """
        """

    Scenario: a file with a byte order mark is read
      * > touch sun/SKILL.md
        """
        ---
        name: sun
        ---
        ## Steps

        * one
        * two
        """
      * > bom sun/SKILL.md
      * > eli sun
        """
        sun/SKILL.md:1 description missing
        sun/SKILL.md:6 bullet * > -
        sun/SKILL.md:7 bullet * > -
        """
