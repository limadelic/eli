Feature: Path

  Rule: printed path is the path as given

    Scenario: an absolute path prints absolute
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude rando $HOME/.claude/skills/rando.md
        """
      * > eli $HOME/.claude/skills/CLAUDE.local.md
        """
        /.claude/skills/CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

    Scenario: a relative path prints as typed
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude rando $HOME/.claude/skills/rando.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """
