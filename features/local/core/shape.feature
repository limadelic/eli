Feature: Core shape

  Rule: Locals is the first section of a core local

    @local:local/core/shape/latelocals
    Scenario: Locals after another section is reported
      * > cat CLAUDE.local.md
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

    @local:local/core/shape/h1locals
    Scenario: a Locals title of one hash is reported
      * > cat CLAUDE.local.md
        """
        # Locals
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape "# Locals" is not a section, use "## Locals"
        """
