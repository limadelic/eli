Feature: File

  Rule: a config that does not parse is reported

    @local:cli/config/file/badyml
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
        .eli.yml does not parse
        """

    @local:cli/config/file/brokenyml
    Scenario: a config that does not parse stops local and solo
      * > eli CLAUDE.local.md
        """
        .eli.yml does not parse
        """
      * > eli solo moon
        """
        .eli.yml does not parse
        """
