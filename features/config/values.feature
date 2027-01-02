Feature: Values

  Values checks the values of a config: a good value keeps a local silent, and a bad value is reported, and the CLAUDE.md is not checked, and it stops solo.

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

  Rule: with no config, a skill has 7 sections, 7 steps and a dash

    @local:defaults
    Scenario: a skill over the defaults is reported
      * > cat bullet/SKILL.md
        """
        ---
        name: bullet
        description: Fixture.
        ---
        ## a

        * one
        """
      * > cat sections/SKILL.md
        """
        ---
        name: sections
        description: Fixture.
        ---
        ## a

        ## b

        ## c

        ## d

        ## e

        ## f

        ## g

        ## h
        """
      * > cat steps/SKILL.md
        """
        ---
        name: steps
        description: Fixture.
        ---
        ## a

        One.

        Two.

        Three.

        Four.

        Five.

        Six.

        Seven.

        Eight.
        """
      * > eli .
        """
        bullet/SKILL.md:7 bullet * must be -
        sections/SKILL.md:19 sections 8 > 7, cut or merge 1
        steps/SKILL.md:21 steps 8 > 7, cut 1 or split the section
        """

  Rule: a config does not change a CLAUDE.md

    @local:claudeapply
    Scenario: bullet, sections, steps and patterns do not change the findings
      * > cat .eli.yml
        """
        sections: 1
        steps: 1
        bullet: "*"
        patterns:
          duo:
            claude: CLAUDE.md
            skill: .claude/skills/{name}/SKILL.md
        """
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet * must be -
        """

  Rule: the config sample of the README is silent

    @local:sample
    Scenario: the config sample of the README is silent
      * > cat .eli.yml
        """
        branches: [mars, moon]
        """
      * > eli CLAUDE.md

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

  Rule: a bad value stops, and the CLAUDE.md is not checked

    @local:claudebad
    Scenario: a bad value is reported and no bullet is shown
      * > cat .eli.yml
        """
        bullet: x
        """
      * > eli CLAUDE.md
        """
        .eli.yml bullet: invalid value "x"
        """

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
