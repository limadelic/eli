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

  Rule: good values keep a local silent

    @local:quietsteps
    Scenario: a local is silent under good steps, step and bullet
      * > cat .eli.yml
        """
        steps: 1
        step: 10
        bullet: "*"
        """
      * > eli CLAUDE.local.md

  Rule: a bad value stops solo too

    @local:soloval
    Scenario: a bad value stops eli solo
      * > cat .eli.yml
        """
        sections: off
        """
      * > eli solo moon
        """
        .eli.yml sections: invalid value "off"
        """

  Rule: a local limit can only be lowered

    @local:highlimit
    Scenario: a local limit over the shipped one is reported
      * > cat .eli.yml
        """
        local:
          Locals:
            chars: 300
        """
      * > cat short/SKILL.md
        """
        ---
        name: short
        ---

        * x
        """
      * > eli short
        """
        .eli.yml local.Locals.chars: invalid value 300
        """

    @local:samelimit
    Scenario: a local limit equal to the shipped one is allowed
      * > cat .eli.yml
        """
        local:
          Locals:
            max: 10
        """
      * > eli short
