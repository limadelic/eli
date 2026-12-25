Feature: Silo

  Rule: which local is checked

    Scenario: the local of this folder is checked
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nohuman names the human
        """

    Scenario: a folder with no local is reported
      * > eli local
        """
        no file $HOME/.claude/skills/CLAUDE.local.md
        """

    Scenario: a folder with the name of a local is not a local
      * > touch CLAUDE.local.md/notes.md
        """
        - moon: main lane
        """
      * > eli local
        """
        no file $HOME/.claude/skills/CLAUDE.local.md
        """

    @todo
    Scenario: a file that only ends in CLAUDE.local.md is not a local
      * > touch xCLAUDE.local.md
        """
        ## Rules

        - main lane here
        """
      * > eli xCLAUDE.local.md
        """
        """

    Scenario: the checked file is named
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        """
      * > touch deep/CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > cd deep
      * > eli local
        """
        $HOME/.claude/skills/deep/CLAUDE.local.md is clean
        """

  Rule: what a local must pass

    Scenario: a clean local passes
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md is clean
        """
