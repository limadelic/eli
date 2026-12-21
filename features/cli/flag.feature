Feature: Flag

  Rule: defaults

  Scenario: a config flag with no value is a usage error
    * > touch CLAUDE.local.md
      """
      ## Rules

      - moon: the human asked
      """
    * > eli CLAUDE.local.md --config
      """
      usage: --config needs a value, use a yml file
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

        - moon: the human asked
        """
      * > eli --bogus CLAUDE.local.md
        """
        usage: unknown flag "--bogus", use --config, --pattern, --profile or --rules
        """

    Scenario: an unknown short flag is refused
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli -x CLAUDE.local.md
        """
        usage: unknown flag "-x", use --config, --pattern, --profile or --rules
        """

    Scenario: a file that starts with a dash is given with ./
      * > touch -x.md
        """
        ## Rules

        * moon: main lane
        """
      * > eli --profile local ./-x.md
        """
        ./-x.md:3 bullet * > -
        """

    Scenario: a bare dash is a file name
      * > eli -
        """
        no file -
        """

    Scenario: a usage error comes before the config is read
      * > touch .eli.yml
        """
        width: [
        """
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli -x CLAUDE.local.md 2>&1 | wc -l
        """
        1
        """

    Scenario: a usage error hides a broken config
      * > touch .eli.yml
        """
        width: [
        """
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli -x CLAUDE.local.md
        """
        usage: unknown flag "-x", use --config, --pattern, --profile or --rules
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
