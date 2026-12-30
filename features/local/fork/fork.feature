Feature: Fork

  Rule: eli local fork checks the local of the fork

    @local:local/fork/forkmars
    Scenario: the local of a fork is checked by its name
      * > cat CLAUDE.local.mars.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - mars: the human asked
        - moon: main lane
        """
      * > eli local fork mars
        """
        $HOME/.claude/skills/CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """
