Feature: Size

  Rule: a CLAUDE.md has 200 lines at most

    Scenario: a CLAUDE.md of 201 lines fails
      * > lines 201 mars/CLAUDE.md
      * > eli mars
        """
        mars/CLAUDE.md:201 size 201 > 200
        """

    Scenario: a CLAUDE.md of 200 lines is clean
      * > lines 200 moon/CLAUDE.md
      * > eli moon
        """
        """

    Scenario: the lines of a top pair count in the size
      * > lines 201 mars/CLAUDE.md
        """
        ---
        ---
        """
      * > eli mars
        """
        mars/CLAUDE.md:201 size 201 > 200
        """
