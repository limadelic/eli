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

  Rule: a gig line needs the gig check

    Scenario: a gig line is reported without the gig check
      * > touch CLAUDE.local.md
        """
        ## Rules

        - gig: solo
        """
      * > eli local CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/gig only a solo has a gig
        """
