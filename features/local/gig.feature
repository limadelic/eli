Feature: Local gig

  The gig line is a rule that says the one job of the agent: - gig: words. `eli local gig` reports a local where it is missing, and a fork that has one.

  Rule: the gig check needs a gig line

    @local:nogig
    Scenario: a local with no gig line is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli local gig CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/gig needs a gig line, add "- gig: <words>" to "## Rules"
        """

  Rule: a local with only its heading is silent at the gig check

    @local:headgig
    Scenario: a heading-only local is silent
      * > cat CLAUDE.local.md
        """
        # mars
        """
      * > eli local gig CLAUDE.local.md

  Rule: a fork has no gig line

    @local:forkgig
    Scenario: a fork local with a gig line is reported
      * > cat CLAUDE.local.mars.md
        """
        ## Riley

        ## Rules
        - gig: solo
        """
      * > eli local CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:4 local/gig a fork has no gig line, cut it
        """

    @local:forkstar
    Scenario: a fork local with a star gig line is reported
      * > cat CLAUDE.local.mars.md
        """
        ## Riley

        ## Rules
        * gig: solo
        """
      * > eli local CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:4 bullet * must be -
        CLAUDE.local.mars.md:4 local/gig a fork has no gig line, cut it
        """
