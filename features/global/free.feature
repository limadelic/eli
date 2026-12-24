@gem
Feature: Global free

  Rule: without a global key any heading is a region

    Scenario: a file with only Shortcuts and one bullet is clean
      * > touch ~/.claude/CLAUDE.md
        """
        # Shortcuts
        - a
        """
      * > eli global
        """
        """

    Scenario: any heading is fine
      * > touch ~/.claude/CLAUDE.md
        """
        # Mars
        # Sol
        """
      * > eli global
        """
        """
