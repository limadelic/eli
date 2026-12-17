Feature: Nohuman

  Rule: local/nohuman

    Scenario: the human hits
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: the human asked
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nohuman names the human
        """
      * exit 1

    Scenario: The Human hits
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: The Human asked
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/nohuman names the human
        """
      * exit 1

    Scenario: clean lines are clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: the humane way
        - walter: humans first
        """
      * > eli CLAUDE.local.md
        """
        """
