Feature: Role

  Rule: a core local with a role runs the role check

    Scenario: a local with no role line is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli local role CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/role needs a role line
        """

    Scenario: a local with a role line is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - role: idol
        - moon: main lane
        """
      * > eli local role CLAUDE.local.md
        """
        """

  Rule: a role line needs the role check

    Scenario: a role line is reported without the role check
      * > touch CLAUDE.local.md
        """
        ## Rules

        - role: idol
        """
      * > eli local CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/role only an idol or core has a role
        """
