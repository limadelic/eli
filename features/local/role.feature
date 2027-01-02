Feature: Local role

  The role line is a rule that says what kind of agent the local is for: - role: words. `eli local role` reports a local where it is missing.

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
