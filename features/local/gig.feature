@gem
Feature: Gig

  Rule: a solo local with a gig runs the gig check

    Scenario: a local with no gig line is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli local gig CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/gig needs a gig line
        """

    Scenario: a local with a gig line is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - gig: solo
        - moon: main lane
        """
      * > eli local gig CLAUDE.local.md
        """
        """

    Scenario: gig mode still runs every normal local rule
      * > touch CLAUDE.local.md
        """
        # Locals

        - main lane here
        """
      * > eli local gig CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/gig needs a gig line
        CLAUDE.local.md:1 local/shape "# Locals" is not a section, use "## Locals"
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

  Rule: a core or plain local may have a gig line

    Scenario: a core local with a gig line is clean
      * > touch CLAUDE.local.md
        """
        ## Locals

        - sol: /x/CLAUDE.local.sol.md

        ## Riley

        ## Rules
        - gig: owns the moon base.
        """
      * > eli local CLAUDE.local.md
        """
        """

  Rule: a fork has no gig line

    Scenario: a fork local with a gig line is reported
      * > touch CLAUDE.local.mars.md
        """
        ## Riley

        ## Rules
        - gig: solo
        """
      * > eli local CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:4 local/gig a fork has no gig
        """

    Scenario: a fork local with no gig line is clean
      * > touch CLAUDE.local.mars.md
        """
        ## Riley

        ## Rules
        - moon: main lane
        """
      * > eli local CLAUDE.local.mars.md
        """
        """

    Scenario: a fork local with a gig line is reported under gig mode
      * > touch CLAUDE.local.mars.md
        """
        ## Riley

        ## Rules
        - gig: solo
        """
      * > eli local gig CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:4 local/gig a fork has no gig
        """

    Scenario: a fork local with no gig line is clean under gig mode
      * > touch CLAUDE.local.mars.md
        """
        ## Riley

        ## Rules
        - moon: main lane
        """
      * > eli local gig CLAUDE.local.mars.md
        """
        """
