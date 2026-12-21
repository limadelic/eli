Feature: Fork

  Rule: which local is checked

    Scenario: the local of a fork is checked by its name
      * > touch CLAUDE.local.mars.md
        """
        ## Rules

        - mars: the human asked
        """
      * > eli local fork mars
        """
        CLAUDE.local.mars.md:3 local/nohuman names the human
        """

    Scenario: a missing local is reported
      * > eli local fork mars
        """
        no file $HOME/.claude/skills/CLAUDE.local.mars.md
        """

    Scenario: a fork with no name is refused
      * > eli local fork
        """
        usage: eli local [fork <name>]
        """
