Feature: File

  Background:
    * > touch short/SKILL.md
      """
      ---
      name: short
      description: Fixture.
      ---
      """

  Rule: defaults

  Scenario: a missing config file is reported
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: the human asked
      """
    * > eli --config nope.yml CLAUDE.local.md
      """
      no file nope.yml
      """

  Scenario: a folder is not a config file
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: the human asked
      """
    * > touch sub/notes.md
      """
      Fixture.
      """
    * > eli --config sub CLAUDE.local.md
      """
      no file sub
      """

  Scenario: an empty device is an empty config
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: the human asked
      """
    * > eli --config /dev/null CLAUDE.local.md
      """
      CLAUDE.local.md:3 local/nohuman names the human
      """

  Rule: a config that cannot be read

    Scenario Outline: a config that does not parse is reported
      * > touch <config>
        """
        a: [unclosed
        """
      * > cd <folder>
      * > eli <args>
        """
        <output>
        """

      Examples:
        | where   | config           | folder | args                   | output                     |
        | home    | .eli.yml         | .      | short                  | .eli.yml does not parse    |
        | project | proj/.eli.yml    | proj   | ../short               | .eli.yml does not parse    |
        | flag    | bad.yml          | .      | --config bad.yml short | bad.yml does not parse     |

    Scenario Outline: a folder named .eli.yml is skipped
      * > touch <folder>/.eli.yml/notes.md
        """
        Fixture.
        """
      * > cd <folder>
      * > eli <args>
        """
        """

      Examples:
        | where   | folder | args     |
        | home    | .      | short    |
        | project | proj   | ../short |

    Scenario: a config from stdin is read one time
      * > touch cfg.yml
        """
        width: 80
        """
      * > eli --config /dev/stdin short < cfg.yml
        """
        unknown rule width
        """

    Scenario: a config reached by two spellings is read one time
      * > touch .eli.yml
        """
        width: 80
        """
      * > eli --config .ELI.yml short 2>&1 | wc -l
        """
        1
        """

    Scenario: a config that cannot be read is reported
      * > touch .eli.yml
        """
        steps: 3
        """
      * > chmod 000 .eli.yml
      * > eli short
        """
        .eli.yml cannot be read
        """

    Scenario Outline: a config that is not a map is reported
      * > touch .eli.yml
        """
        <config>
        """
      * > eli short
        """
        .eli.yml is not a map
        """

      Examples:
        | config |
        | hello  |
        | - a    |

    Scenario: a config with a constructor key names the unknown rule
      * > touch .eli.yml
        """
        constructor: 1
        """
      * > eli short
        """
        .eli.yml unknown rule constructor
        """

    Scenario: a config that is null is not a map
      * > touch .eli.yml
        """
        ~
        """
      * > eli short
        """
        .eli.yml is not a map
        """
