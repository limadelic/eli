Feature: Nohuman

  Rule: what a local must pass

    Scenario: a ruling that names the human is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nohuman names the human
        """

  Rule: local/nohuman

    Scenario: The Human hits
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: The Human asked
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nohuman names the human
        """

    Scenario: clean lines are clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: the humane way
        - saturn: humans first
        """
      * > eli CLAUDE.local.md
        """
        """
