Feature: Nohuman

  Rule: a ruling does not name the human

    @local:rows/human
    Scenario: a ruling that names the human is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        - mars: The Human asked
        - saturn: the humane way
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nohuman names the human, cut the name
        """
