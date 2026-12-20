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

