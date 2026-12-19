Feature: Local

  Rule: which local is checked

    Scenario: the local of this folder is checked
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: Fuck this
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/swear has a swear word
        """

    Scenario: the local of a fork is checked by its name
      * > touch CLAUDE.local.luna.md
        """
        ## Rules

        - luna: Fuck this
        """
      * > eli local fork luna
        """
        CLAUDE.local.luna.md:3 local/swear has a swear word
        """

    Scenario: a missing local is reported
      * > eli local fork luna
        """
        no file CLAUDE.local.luna.md
        """

    Scenario: a fork with no name is refused
      * > eli local fork
        """
        usage: eli local [fork <name>]
        """

  Rule: what a local must pass

    Scenario: a clean local passes
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: main lane
        """
      * > eli local
        """
        """

    Scenario: a ruling with no key is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - main lane here
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a ruling with no words is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit:
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a key of more than 3 words is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit code now: no exit-code steps
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keylen key has more than 3 words
        """

    Scenario: a ruling with a date is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: shipped 2026-12-08
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/nodate has a date
        """

    Scenario: a ruling that names the human is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: the human asked
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/nohuman names the human
        """

    Scenario: a ruling with a swear word is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - walter: the Shit happens
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/swear has a swear word
        """

    Scenario: a key used two times is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: main lane
        - dude: again
        """
      * > eli local
        """
        CLAUDE.local.md:4 local/dupkey repeats key dude
        """

    Scenario: a Locals row with no absolute path is reported
      * > touch CLAUDE.local.md
        """
        # Locals

        - luna: skills/luna.md
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/index row is not a path
        """

  Rule: what shape a local has

    Scenario: a local with riley, todo and rules passes
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Todo

        - cukes: write the shape of a local

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        """

    Scenario: a local with no todo passes
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        """

    Scenario: a section in the wrong order is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say the result first

        ## Riley

        - "Get eli local done."
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Riley" must be before "## Rules"
        """

    Scenario: an unknown section is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Lanes

        - walter: the ls branch

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Lanes" is not a section, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: rows under no section is reported
      * > touch CLAUDE.local.md
        """
        # luna

        - dude: first row
        - walter: second row

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/shape row is under no section, use "## Riley", "## Todo" or "## Rules"
        """
