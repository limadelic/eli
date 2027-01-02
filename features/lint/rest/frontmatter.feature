Feature: Frontmatter

  Rule: frontmatter is checked on every file

    @local:badfront
    Scenario: frontmatter that does not parse is reported, and the next file is still checked
      * > cat mars/SKILL.md
        """
        ---
        name: [mars
        description: Fixture.
        ---
        """
      * > cat moon/SKILL.md
        """
        ---
        description: Fixture.
        ---
        """
      * > eli mars moon
        """
        mars/SKILL.md:2 frontmatter does not parse: did not find expected ',' or ']'
        moon/SKILL.md:1 name missing
        """
