Feature: Role

  Role checks the role line of a local, and the gig line. A fork has no gig line.

  Rule: the role check needs a role line

    @local:norole
    Scenario: a local with no role line is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - main lane here
        """
      * > eli local role CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/role needs a role line, add "- role: <words>" to "## Rules"
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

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

  Rule: a role line needs the role check

    @local:role
    Scenario: a role line is reported without the role check
      * > cat CLAUDE.local.md
        """
        ## Rules

        - role: idol
        """
      * > eli local CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/role only an idol or core has a role line, check it with eli local role
        """

    @local:starrole
    Scenario: a star role line is reported without the role check
      * > cat CLAUDE.local.md
        """
        ## Rules

        * role: idol
        """
      * > eli local CLAUDE.local.md
        """
        CLAUDE.local.md:3 bullet * must be -
        CLAUDE.local.md:3 local/role only an idol or core has a role line, check it with eli local role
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
