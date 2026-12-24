@gem
Feature: Twice

  Rule: each section is used one time

    Scenario: a second riley in a core is reported once
      * > touch CLAUDE.local.md
        """
        ## Riley
        - "Get eli local done."

        ## Rules
        - kld: say the result first

        ## Riley
        - "Get eli fix done."
        """
      * > eli CLAUDE.local.md 2>&1 | paste -s - | grep -x "CLAUDE.local.md:7 local/shape \"## Riley\" is already at line 1"
        """
        CLAUDE.local.md:7 local/shape "## Riley" is already at line 1
        """

    Scenario: a second rules in a fork is reported once
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Get eli local done."

        ## Rules
        - kld: say the result first

        ## Rules
        - mond: keep it small
        """
      * > eli CLAUDE.local.mars.md 2>&1 | paste -s - | grep -x "CLAUDE.local.mars.md:7 local/shape \"## Rules\" is already at line 4"
        """
        CLAUDE.local.mars.md:7 local/shape "## Rules" is already at line 4
        """

    Scenario: a second Locals in a core is reported once
      * > touch CLAUDE.local.md
        """
        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md

        ## Locals
        - nova: $HOME/.claude/skills/nova.md
        """
      * > eli CLAUDE.local.md 2>&1 | paste -s - | grep -x "CLAUDE.local.md:4 local/shape \"## Locals\" is already at line 1"
        """
        CLAUDE.local.md:4 local/shape "## Locals" is already at line 1
        """

    Scenario: two Locals in a fork are each not for a fork
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Get eli local done."

        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md

        ## Locals
        - nova: $HOME/.claude/skills/nova.md
        """
      * > eli CLAUDE.local.mars.md 2>&1 | paste -sd "|" - | grep -x 'CLAUDE.local.mars.md:4 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"|CLAUDE.local.mars.md:7 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"'
        """
        CLAUDE.local.mars.md:4 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"|CLAUDE.local.mars.md:7 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: an h1 Locals and an h2 Locals in a core are not a second section
      * > touch CLAUDE.local.md
        """
        # Locals
        - pluto: $HOME/.claude/skills/pluto.md

        ## Locals
        - nova: $HOME/.claude/skills/nova.md
        """
      * > eli CLAUDE.local.md 2>&1 | paste -s - | grep -x 'CLAUDE.local.md:1 local/shape "# Locals" is not a section, use "## Locals"'
        """
        CLAUDE.local.md:1 local/shape "# Locals" is not a section, use "## Locals"
        """
