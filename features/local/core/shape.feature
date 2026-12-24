@gem
Feature: Core shape

  Rule: "## Locals" is the first section of a core local

    Scenario: Locals after Rules is reported
      * > touch CLAUDE.local.md
        """
        ## Rules
        - kld: say the result first

        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/shape "## Locals" must be the first section
        """

    Scenario: Locals after Riley is reported
      * > touch CLAUDE.local.md
        """
        ## Riley
        - "Get eli local done."
    
        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/shape "## Locals" must be the first section
        """
    
    Scenario: an h1 Locals is reported
      * > touch CLAUDE.local.md
        """
        # Locals
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape "# Locals" is not a section, use "## Locals"
        """

    Scenario: a title, Locals, Riley and Rules are clean
      * > touch CLAUDE.local.md
        """
        # mars

        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md

        ## Riley
        - "Get eli local done."

        ## Rules
        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a core with no Locals is clean
      * > touch CLAUDE.local.md
        """
        ## Todo
        - cukes: write the core shape
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a core with a riley is clean
      * > touch CLAUDE.local.md
        """
        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md

        ## Riley
        - "Get eli local done."
        """
      * > eli CLAUDE.local.md
        """
        """
