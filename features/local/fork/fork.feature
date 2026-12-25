Feature: Fork

  Rule: which local is checked

    Scenario: the local of a fork is checked by its name
      * > touch CLAUDE.local.mars.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - mars: the human asked
        """
      * > eli local fork mars
        """
        $HOME/.claude/skills/CLAUDE.local.mars.md:7 local/nohuman names the human
        """

    Scenario: a missing local is reported
      * > eli local fork mars
        """
        no file $HOME/.claude/skills/CLAUDE.local.mars.md
        """

