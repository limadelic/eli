Feature: Config

  Background:
    * > touch short/SKILL.md
      """
      ---
      name: short
      description: Fixture.
      ---
      """

  Scenario: the config of the folder wins over the config above it
    * > touch .eli.yml
      """
      steps: 5
      """
    * > touch proj/.eli.yml
      """
      steps: 1
      """
    * > touch proj/mix/SKILL.md
      """
      ---
      name: mix
      description: Fixture.
      ---
      ## a

      - one
      - two
      """
    * > cd proj
    * > eli mix
      """
      mix/SKILL.md:8 steps 2 > 1
      """

  Scenario: the config flag wins over the config of the folder
    * > touch .eli.yml
      """
      steps: 5
      """
    * > touch flag.yml
      """
      steps: 1
      """
    * > touch mix/SKILL.md
      """
      ---
      name: mix
      description: Fixture.
      ---
      ## a

      - one
      - two
      """
    * > eli --config flag.yml mix
      """
      mix/SKILL.md:8 steps 2 > 1
      """

  Scenario: keys from two configs add up
    * > touch .eli.yml
      """
      sections: 2
      """
    * > touch flag.yml
      """
      steps: 1
      """
    * > touch mix/SKILL.md
      """
      ---
      name: mix
      description: Fixture.
      ---
      ## a

      - one
      - two

      ## b

      ## c
      """
    * > eli --config flag.yml mix
      """
      mix/SKILL.md:8 steps 2 > 1
      mix/SKILL.md:12 sections 3 > 2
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

  Rule: readme sample

    Scenario: the README config sample loads clean
      * > sample .eli.yml from the README
      * > eli short
        """
        """

  Rule: defaults

    Scenario: the defaults are 7 sections, 7 steps, 255 chars and a dash
      * > touch .eli.yml
        """
        """
      * > touch sections/SKILL.md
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
      * > touch steps/SKILL.md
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
      * > touch step/SKILL.md
        """
        ---
        name: step
        description: Fixture.
        ---
        ## a

        aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
        """
      * > touch bullet/SKILL.md
        """
        ---
        name: bullet
        description: Fixture.
        ---
        ## a

        * one
        """
      * > eli .
        """
        bullet/SKILL.md:7 bullet * > -
        sections/SKILL.md:19 sections 8 > 7
        step/SKILL.md:7 step 256 > 255
        steps/SKILL.md:21 steps 8 > 7
        """

  Scenario: a missing config file is reported
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: Fuck this
      """
    * > eli --config nope.yml CLAUDE.local.md
      """
      no file nope.yml
      """

  Scenario: a folder is not a config file
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: Fuck this
      """
    * > touch sub/notes.md
      """
      Fixture.
      """
    * > eli --config sub CLAUDE.local.md
      """
      no file sub
      """

  Scenario: a config flag with no value is a usage error
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: Fuck this
      """
    * > eli CLAUDE.local.md --config
      """
      usage: --config needs a value, use a yml file
      """


  Scenario: an empty device is an empty config
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: Fuck this
      """
    * > eli --config /dev/null CLAUDE.local.md
      """
      CLAUDE.local.md:3 local/swear has a swear word
      """
