Feature: File

  Rule: a config that does not parse is reported

    @local:badyml
    Scenario: a config that does not parse is reported
      * > cat .eli.yml
        """
        a: [unclosed
        """
      * > cat short/SKILL.md
        """
        ---
        name: short
        description: Fixture.
        ---
        """
      * > eli short
        """
        .eli.yml:1 does not parse
        """

    @local:brokenyml
    Scenario: a config that does not parse stops local and solo
      * > eli CLAUDE.local.md
        """
        .eli.yml:1 does not parse
        """
      * > eli solo moon
        """
        .eli.yml:1 does not parse
        """
