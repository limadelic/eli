Feature: Exit code

  Scenario: a clean file exits 0
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: main lane
      """
    * > eli CLAUDE.local.md
      """
      """
    * > echo $?
      """
      0
      """

  Scenario: a finding exits 1
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: Fuck this
      """
    * > eli CLAUDE.local.md
      """
      CLAUDE.local.md:3 local/swear has a swear word
      """
    * > echo $?
      """
      1
      """

  Scenario: a usage error exits 2
    * > eli local fork
      """
      usage: eli local [fork <name>]
      """
    * > echo $?
      """
      2
      """

  Scenario: a missing file exits 2
    * > eli nothere.md
      """
      no file nothere.md
      """
    * > echo $?
      """
      2
      """
