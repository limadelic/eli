Feature: Size

  Rule: a CLAUDE.md has 200 lines at most

    @bigclaude
    Scenario: a CLAUDE.md of 201 lines fails
      * > eli mars
        """
        mars/CLAUDE.md:201 size 201 > 200, cut 1
        """
