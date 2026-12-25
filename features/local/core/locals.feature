Feature: Locals

  Rule: what a local must pass

    Scenario: a Locals row with no absolute path is reported
      * > touch CLAUDE.local.md
        """
        ## Locals

        - mars: skills/mars.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/index row is not a path
        """

    Scenario: a local with a byte order mark is read
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > bom CLAUDE.local.md
      * > eli CLAUDE.local.md
        """
        """

  Rule: local/index

    Scenario: a row with an absolute path is clean
      * > touch CLAUDE.local.md
        """
        ## Locals

        - moon ⑂ pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a row with no colon space hits
      * > touch CLAUDE.local.md
        """
        ## Locals

        - moon pluto $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

    Scenario: a value that is not a path hits
      * > touch CLAUDE.local.md
        """
        ## Locals

        - pro: Pro work goes to the sol.nova ⑂ pro fork.
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index row is not a path
        """

    Scenario: an absolute path that does not exist is clean
      * > touch CLAUDE.local.md
        """
        ## Locals

        - moon: $HOME/.claude/skills/missing.md
        """
      * > eli CLAUDE.local.md
        """
        """
