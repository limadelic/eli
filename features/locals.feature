Feature: Locals

  Rule: local/index

    Scenario: a row with a path that exists is clean
      * > touch rando.md
        """
        rando
        """
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude ⑂ rando: $HOME/.claude/skills/rando.md
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a row with no colon space hits
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude rando $HOME/.claude/skills/rando.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """
      * exit 1

    Scenario: a value that is not a path hits
      * > touch CLAUDE.local.md
        """
        # Locals

        - pro: Pro work goes to the rec.kent ⑂ pro fork.
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index row is not a path
        """
      * exit 1

    Scenario: a path that does not exist hits
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude: $HOME/.claude/skills/missing.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index path does not exist
        """
      * exit 1
