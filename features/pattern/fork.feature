Feature: Fork

  Rule: each fork in the locals index has its own local

    Background:
      * > touch moon/CLAUDE.local.md
        """
        ## Rules
        - moon: Fixture.

        # Locals
        - nova: /moon/nova.md
        - sol: /moon/sol.md
        """

    Scenario: a fork with its local is clean
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Rules
        - nova: Fixture.
        """
      * > touch moon/CLAUDE.local.sol.md
        """
        ## Rules
        - sol: Fixture.
        """
      * > eli --pattern fork moon
        """
        """

    Scenario: each missing fork local is reported in row order
      * > eli --pattern fork moon
        """
        moon fork/local has no file CLAUDE.local.nova.md
        moon fork/local has no file CLAUDE.local.sol.md
        """

    Scenario: a fork local is linted by the local rules
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Rules
        - nova: shipped 2026-12-08
        """
      * > touch moon/CLAUDE.local.sol.md
        """
        ## Rules
        - sol: Fixture.
        """
      * > eli --pattern fork moon
        """
        moon/CLAUDE.local.nova.md:2 local/nodate has a date
        """

  Rule: a folder with no forks gives nothing

    Scenario: a folder with no local is clean
      * > touch mars/CLAUDE.md
        """
        # Mars
        """
      * > eli --pattern fork mars
        """
        """

    Scenario: a local with no locals index is clean
      * > touch mars/CLAUDE.local.md
        """
        ## Rules
        - mars: Fixture.
        """
      * > eli --pattern fork mars
        """
        """
