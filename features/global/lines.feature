@gem
Feature: Global lines

  Rule: the global CLAUDE.md has 200 lines at most

    Scenario: a global CLAUDE.md of 201 lines fails
      * > lines 201 ~/.claude/CLAUDE.md
      * > eli global
        """
        ~/.claude/CLAUDE.md:201 lines 201 > 200
        """

    Scenario: a global CLAUDE.md of 200 lines is clean
      * > lines 200 ~/.claude/CLAUDE.md
      * > eli global
        """
        """

    Scenario: no global CLAUDE.md is an error
      * > eli global
        """
        no ~/.claude/CLAUDE.md
        """

    Scenario: a global CLAUDE.md of 201 lines fails with no npm eli on the PATH
      * > no npm eli
      * > lines 201 ~/.claude/CLAUDE.md
      * > eli global
        """
        ~/.claude/CLAUDE.md:201 lines 201 > 200
        """
