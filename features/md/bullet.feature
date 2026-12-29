Feature: Bullet

  Rule: a step uses the bullet of the config

    @local:md/bullet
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
