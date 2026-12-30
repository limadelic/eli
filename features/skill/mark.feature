Feature: Mark

  Rule: a bullet of a skill has the mark of the config

    @local:skill/mark/plusmark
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

    @local:skill/mark/starmark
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

    @local:skill/mark/dashmark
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
