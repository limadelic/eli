Feature: Fork plans

  Rule: a fork local can have "## Plans" right after "## Riley"

    Scenario: plans right after the riley are clean
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags."

        ## Plans
        - cut: plans/mars/cut.md

        ## Todo
        - flags: cut them
        """
      * > eli CLAUDE.local.mars.md
        """
        """

    Scenario: plans that are not right after the riley are reported
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags."

        ## Todo
        - flags: cut them

        ## Plans
        - cut: plans/mars/cut.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:7 local/shape "## Plans" must come right after "## Riley"
        """

    Scenario: plans in a core are reported
      * > touch CLAUDE.local.md
        """
        ## Riley
        - "Cut the flags."

        ## Plans
        - cut: plans/moon/cut.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/shape "## Plans" is not a section, use "## Locals", "## Riley", "## Todo" or "## Rules"
        """
