Feature: Global lines

  Rule: the global CLAUDE.md has 200 lines at most

    @bigglobal
    Scenario: a global CLAUDE.md of 201 lines fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:201 lines 201 > 200
        """

    Scenario: no global CLAUDE.md is an error
      * > eli global
        """
        no ~/.claude/CLAUDE.md
        """
