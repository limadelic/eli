Feature: Path

  Rule: printed path is the path as given

    Scenario: an absolute path prints absolute
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude pluto $HOME/.claude/skills/pluto.md
        """
      * > eli $HOME/.claude/skills/CLAUDE.local.md
        """
        /.claude/skills/CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

    Scenario: a relative path prints as typed
      * > touch notes/CLAUDE.local.md
        """
        # Locals

        - dude pluto $HOME/.claude/skills/pluto.md
        """
      * > cd notes
      * > eli ./CLAUDE.local.md
        """
        ./CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

    Scenario: a file under a directory prints the directory as typed
      * > touch .eli.yml
        """
        """
      * > touch agents/x.md
        """
        ---
        description: Fixture.
        ---
        """
      * > eli ./agents
        """
        ./agents/x.md:1 name missing
        """

    Scenario: a directory typed with a trailing slash prints one slash
      * > touch .eli.yml
        """
        """
      * > touch agents/x.md
        """
        ---
        description: Fixture.
        ---
        """
      * > eli agents/
        """
        agents/x.md:1 name missing
        """
