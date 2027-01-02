Feature: Bullet

  Rule: a step uses the bullet of the config

    @local:bullet
    Scenario: a bullet that is not the config bullet is reported
      * > cat .eli.yml
        """
        bullet: "*"
        """
      * > cat dash/SKILL.md
        """
        ---
        name: dash
        description: Fixture.
        ---
        ## a
        * one
        - two
        """
      * > eli dash
        """
        dash/SKILL.md:7 bullet - must be *
        """

  Rule: an item that starts with 1 ends a paragraph

    @local:orderone
    Scenario: an item 1. right under a paragraph is an item
      * > cat CLAUDE.md
        """
        # Moon
        Some text.
        1. a
        """
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet 1. must be -
        """
