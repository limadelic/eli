Feature: Keyed

  Rule: what a local must pass

    Scenario: a ruling with no key is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - main lane here
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a ruling with no words is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit:
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a bare dash row is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say it clean
        -
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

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

    Scenario: a local is read as one from its own folder
      * > touch deep/CLAUDE.local.md
        """
        ## Rules

        - moon main lane
        """
      * > cd deep
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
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

  Rule: profile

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
