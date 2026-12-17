Feature: Locals

  Rule: local/index

    Scenario: a row with a path that exists is clean
      * > touch /tmp/eli_locals/rando.md
        """
        rando
        """
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude ⑂ rando: /tmp/eli_locals/rando.md
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a row with no colon space hits
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude rando /tmp/eli_locals/rando.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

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

    Scenario: a path that does not exist hits
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude: /tmp/eli_locals/missing.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index path does not exist
        """
