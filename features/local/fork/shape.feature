@gem
Feature: Fork shape

  Rule: a fork local starts with "## Riley"

    Scenario: a fork with no riley is reported
      * > touch CLAUDE.local.mars.md
        """
        ## Rules
        - kld: say the result first
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:1 local/shape a fork has no "## Riley"
        """

    Scenario: a riley that is not first is reported
      * > touch CLAUDE.local.mars.md
        """
        ## Rules
        - kld: say the result first

        ## Riley
        - "Get eli local done."
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:4 local/shape "## Riley" must be the first section of a fork
        """

    Scenario Outline: Locals in a fork is reported
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Get eli local done."

        <locals>
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:4 local/shape "<locals>" is not for a fork, use "## Riley", "## Todo" or "## Rules"
        """

      Examples:
        | locals    |
        | ## Locals |
        | # Locals  |

    Scenario: a rejected heading before riley is the only hit
      * > touch CLAUDE.local.mars.md
        """
        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md

        ## Riley
        - "Get eli local done."
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:1 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: a second riley is already at line
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Get eli local done."

        ## Todo
        - cukes: write the fork shape

        ## Riley
        - "Again."
        """
      * > eli CLAUDE.local.mars.md 2>&1 | paste -s - | grep -x "CLAUDE.local.mars.md:7 local/shape \"## Riley\" is already at line 1"
        """
        CLAUDE.local.mars.md:7 local/shape "## Riley" is already at line 1
        """

    Scenario: a title and a riley are clean
      * > touch CLAUDE.local.mars.md
        """
        # mars

        ## Riley
        - "Get eli local done."
        """
      * > eli CLAUDE.local.mars.md
        """
        """

    Scenario: a riley, todo and rules are clean
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Get eli local done."

        ## Todo
        - cukes: write the fork shape

        ## Rules
        - kld: say the result first
        """
      * > eli CLAUDE.local.mars.md
        """
        """

    Scenario: a core with no riley is clean
      * > touch CLAUDE.local.md
        """
        ## Rules
        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """
