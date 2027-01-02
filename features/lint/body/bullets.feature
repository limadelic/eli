Feature: Bullets

  Bullets checks that each item of a list starts with the mark that the .eli.yml sets: -, * or +. A numbered item is reported too.

  Rule: a bullet of a skill has the mark of the config

    @local:plusmark
    Scenario: a numbered and a star bullet under a plus mark are reported
      * > cat .eli.yml
        """
        bullet: "+"
        """
      * > cat plus/SKILL.md
        """
        ---
        name: plus
        description: Fixture.
        ---
        ## a

        Words here.

        1. one
        * two
        """
      * > eli plus
        """
        plus/SKILL.md:9 bullet 1. must be +
        plus/SKILL.md:10 bullet * must be +
        """

    @local:starmark
    Scenario: a plus bullet under a star mark is reported
      * > cat .eli.yml
        """
        bullet: "*"
        """
      * > cat star/SKILL.md
        """
        ---
        name: star
        description: Fixture.
        ---
        ## a

        + one
        * two
        """
      * > eli star
        """
        star/SKILL.md:7 bullet + must be *
        """

    @local:dashmark
    Scenario: a star bullet under a dash mark is reported, a dash one is not
      * > cat .eli.yml
        """
        bullet: "-"
        """
      * > cat dash/SKILL.md
        """
        ---
        name: dash
        description: Fixture.
        ---
        ## a

        - one
        * two
        """
      * > eli dash
        """
        dash/SKILL.md:8 bullet * must be -
        """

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
