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
        .eli.yml:1 does not parse, repair the yaml
        """

    @local:badsol
    Scenario: a word that is a pattern in a config that does not parse names the line
      * > cat .eli.yml
        """
        patterns:
          sol:
            local: {name}/CLAUDE.local.{name}.md
        """
      * > eli sol moon
        """
        .eli.yml:3 does not parse, repair the yaml
        """

    @local:brokenyml
    Scenario: a config that does not parse stops local and solo
      * > eli CLAUDE.local.md
        """
        .eli.yml:1 does not parse, repair the yaml
        """
      * > eli solo moon
        """
        .eli.yml:1 does not parse, repair the yaml
        """
