Feature: Keyed

  Rule: local/keyed

    Scenario: a keyed line with a two-word key is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit: no exit-code steps
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a key with a dash, a dot or a capital is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - names-dashes: one word with a dash
        - ci.watch: one word with a dot
        - Moon: one word with a capital
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a two-word key is clean in any folder
      * > touch deep/CLAUDE.local.md
        """
        ## Rules

        - cuke scope: look at venus cuke test
        """
      * > eli deep/CLAUDE.local.md
        """
        """
      * > cd deep
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a riley quote line in the Riley section is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get ready to undust eli. This is your riley."

        ## Rules

        - moon: main lane
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a riley quote line in another section hits
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get ready to undust eli. This is your riley."

        ## Rules

        - "Get ready to undust eli. This is your riley."
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:7 local/keyed must be "- <key>: <words>"
        """

    Scenario: a fenced row under a heading is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        ```
        - not a ruling
        ```
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: hits from several rules come out in line order
      * > touch CLAUDE.local.md
        """
        ## Rules
        - moon: Fuck this
        - saturn: shipped 2026-12-08
        - main lane here
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:2 local/swear has a swear word
        CLAUDE.local.md:3 local/nodate has a date
        CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

  Rule: profile

    Scenario: a plain path with the local profile hits
      * > touch short/SKILL.md
        """
        ---
        name: short
        description: Fixture.
        ---
        ## Rules
        - no key
        """
      * > eli --profile local short/SKILL.md
        """
        short/SKILL.md:6 local/keyed must be "- <key>: <words>"
        """

    Scenario: a named file with the local profile hits
      * > touch notes.md
        """
        ## Rules

        - main lane here
        """
      * > eli --profile local notes.md
        """
        notes.md:3 local/keyed must be "- <key>: <words>"
        """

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

    Scenario: a row with no words is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say it clean
        - 
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

    Scenario: a row after a Unicode line separator is checked
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say<U+2028>it clean
        - moon main lane
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

    Scenario: a riley quote with a Unicode line separator is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "say<U+2028>it clean"
        """
      * > eli CLAUDE.local.md
        """
        """
