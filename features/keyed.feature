Feature: Keyed

  Rule: local/keyed

    Scenario: a keyed line is clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: main lane
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a keyed line with a two-word key is clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - error exit: no exit-code steps
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a key with a dash, a dot or a capital is clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - names-dashes: one word with a dash
        - ci.watch: one word with a dot
        - Dude: one word with a capital
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: an empty value hits
      * > touch CLAUDE.local.md
        """
        # Lanes

        - error exit:
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a two-word key is clean in any folder
      * > touch deep/CLAUDE.local.md
        """
        # Lanes

        - cuke scope: look at elita cuke test
        """
      * > eli deep/CLAUDE.local.md
        """
        """
      * > cd deep
      * > eli CLAUDE.local.md
        """
        """

    Scenario: an unkeyed line hits in any folder
      * > touch deep/CLAUDE.local.md
        """
        # Lanes

        - main lane here
        """
      * > cd deep
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: an unkeyed line hits
      * > touch CLAUDE.local.md
        """
        ## Lanes

        - main lane here
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a riley quote line in the Riley section is clean
      * > touch CLAUDE.local.md
        """
        ## Lanes

        - dude: main lane

        ## Riley

        - "Get ready to undust eli. This is your riley."
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a riley quote line in another section hits
      * > touch CLAUDE.local.md
        """
        ## Lanes

        - "Get ready to undust eli. This is your riley."

        ## Riley

        - "Get ready to undust eli. This is your riley."
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a fenced row under a heading is clean
      * > touch CLAUDE.local.md
        """
        ## Lanes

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
        # Lanes
        - dude: Fuck this
        - walter: shipped 2026-12-08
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
        ## a
        - no key
        """
      * > eli --profile local short/SKILL.md
        """
        short/SKILL.md:6 local/keyed must be "- <key>: <words>"
        """

    Scenario: a named file with the local profile hits
      * > touch notes.md
        """
        ## Lanes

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
