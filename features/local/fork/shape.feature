Feature: Fork shape

  Rule: a fork local starts with Riley and has no Locals

    @local:forknoriley
    Scenario: a fork with no riley is reported
      * > cat CLAUDE.local.mars.md
        """
        ## Rules
        - kld: say the result first
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:1 local/shape a fork has no "## Riley"
        """

    @local:forksections
    Scenario: Locals and a second riley in a fork are reported
      * > cat CLAUDE.local.mars.md
        """
        ## Riley
        - "Get eli local done."

        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md

        ## Riley
        - "Again."
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:4 local/shape "## Locals" is not for a fork, see eli rules local
        CLAUDE.local.mars.md:7 local/shape "## Riley" is already at line 1
        """

    @local:forkheading
    Scenario: a heading that is not a section in a fork is reported
      * > cat CLAUDE.local.venus.md
        """
        ## Riley
        - "Get eli local done."

        ## Mars
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.venus.md
        """
        CLAUDE.local.venus.md:4 local/shape "## Mars" is not a section, see eli rules local
        """
