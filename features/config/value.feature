@todo
Feature: Value

  Background:
    * > touch short/SKILL.md
      """
      ---
      name: short
      description: Fixture.
      ---
      """

  Rule: invalid value

    Scenario: bad values are reported
      * > touch .eli.yml
        """
        sections: of
        steps: [warn, x]
        step:
        bullet: 5
        """
      * > eli short
        """
        .eli.yml sections: invalid value "of"
        .eli.yml steps: invalid value ["warn","x"]
        .eli.yml step: invalid value null
        .eli.yml bullet: invalid value 5
        """

    Scenario Outline: a bad value is reported
      * > touch .eli.yml
        """
        <config>
        """
      * > eli short
        """
        <output>
        """

      Examples:
        | config              | output                                      |
        | bullet: "1."        | .eli.yml bullet: invalid value "1."         |
        | bullet: [warn, "x"] | .eli.yml bullet: invalid value ["warn","x"] |
        | sections: off       | .eli.yml sections: invalid value "off"      |
        | sections: [warn, 2] | .eli.yml sections: invalid value ["warn",2] |
        | step: {a: 1}        | .eli.yml step: invalid value {"a":1}        |
        | step: 2024-01-01    | .eli.yml step: invalid value "2024-01-01"   |

  Rule: unknown key

    Scenario: an old key is reported
      * > touch .eli.yml
        """
        skill:
        width: 80
        """
      * > eli short
        """
        .eli.yml unknown rule skill
        .eli.yml unknown rule width
        """

  Rule: a 0 is a limit

    Scenario: a 0 in .eli.yml is a limit
      * > touch .eli.yml
        """
        sections: 0
        steps: 0
        step: 0
        """
      * > touch zero/SKILL.md
        """
        ---
        name: zero
        description: Fixture.
        ---
        ## a

        One.
        """
      * > eli zero
        """
        zero/SKILL.md:5 sections 1 > 0
        zero/SKILL.md:7 step 4 > 0
        zero/SKILL.md:7 steps 1 > 0
        """

  Rule: an empty global is valid

    Scenario: an empty global in a config is not an error
      * > touch .eli.yml
        """
        global:
        """
      * > eli short
        """
        """
