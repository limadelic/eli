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
