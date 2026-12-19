Feature: Shape

  Rule: local/shape

    Scenario: a fenced heading is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: say the result first

        ```
        # Lanes
        ```
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: no riley section is clean
      * > touch CLAUDE.local.md
        """
        ## Todo

        - cukes: write the shape of a local

        ## Rules

        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a title is clean
      * > touch CLAUDE.local.md
        """
        # mars

        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: Locals last is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say the result first

        # Locals

        - dude ⑂ pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: Locals before Rules hits
      * > touch CLAUDE.local.md
        """
        # Locals

        - dude ⑂ pluto: $HOME/.claude/skills/pluto.md

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Rules" must be before "# Locals"
        """

    Scenario: a local with Windows line ends is checked
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say it clean

        ## Riley

        - "Get eli local done."
        """
      * > unix2dos CLAUDE.local.md
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:5 local/shape "## Riley" must be before "## Rules"
        """

    Scenario: spaces after a heading are clean
      * > touch CLAUDE.local.md
        """
        ## Rules   

        - kld: say it clean
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a heading with no name hits
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say it clean

        ## 

        - dude: main lane
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:5 local/shape "##" is not a section, use "## Riley", "## Todo" or "## Rules"
        """
