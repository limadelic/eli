Feature: Role

  Rule: the role check needs a role line

    @local:local/core/fields/norole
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

  Rule: a role line needs the role check

    @local:local/core/fields/role
    Scenario: a role line is reported without the role check
      * > cat CLAUDE.local.md
        """
        ## Rules

        - role: idol
        """
      * > eli local CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/role a role line needs eli local role
        """
