Feature: Nohuman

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
