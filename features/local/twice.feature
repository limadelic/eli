Feature: Twice

  Rule: each section is used one time

    @local:local/lines/twice
    Scenario: a second riley and a second rules are reported
      * > cat CLAUDE.local.md
        """
        ## Riley
        - "Get eli local done."

        ## Rules
        - kld: say the result first

        ## Riley
        - "Again."

        ## Rules
        - moon: main lane
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:7 local/shape "## Riley" is already at line 1
        CLAUDE.local.md:10 local/shape "## Rules" is already at line 4
        """
