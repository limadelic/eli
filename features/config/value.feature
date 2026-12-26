@todo
Feature: Value

  Rule: a bad value is reported

    @local:badvalues
    Scenario: bad values are reported
      * > cat .eli.yml
        """
        sections: of
        steps: [warn, x]
        step:
        bullet: 5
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
        .eli.yml sections: invalid value "of"
        .eli.yml steps: invalid value ["warn","x"]
        .eli.yml step: invalid value null
        .eli.yml bullet: invalid value 5
        """
