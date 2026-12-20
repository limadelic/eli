Feature: Flag

  Rule: defaults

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

  Rule: profile

    Scenario: an unknown profile is a usage error
      * > eli --profile nope short/SKILL.md
        """
        usage: unknown profile "nope", use skill or local
        """

    Scenario: a profile flag with no value is a usage error
      * > eli --profile
        """
        usage: --profile needs a value, use skill or local
        """

    Scenario: an unknown flag is refused
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: Fuck this
        """
      * > eli --bogus CLAUDE.local.md
        """
        usage: unknown flag "--bogus", use --config, --profile or --rules
        """

  Rule: --rules

    Scenario: the local rules take no files
      * > eli --rules local x.md
        """
        usage: --rules takes no files
        """

    Scenario: an unknown rules profile is a usage error
      * > eli --rules nope short/SKILL.md
        """
        usage: unknown rules profile "nope", use local
        """

    Scenario: a config flag with an empty value is a usage error
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli --config "" CLAUDE.local.md
        """
        usage: --config needs a value, use a yml file
        """
