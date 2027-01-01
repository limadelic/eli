Feature: Found

  Rule: eli local checks the local of this folder

    @local:deep
    Scenario: the checked file is named
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        """
      * > cat deep/CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > cd deep
      * > eli local
        """
        $HOME/.claude/skills/deep/CLAUDE.local.md is clean
        """

    Scenario: a folder with no local is reported
      * > eli local
        """
        no file $HOME/.claude/skills/CLAUDE.local.md, check the path
        """

    Scenario: a named folder with no local is reported
      * > mkdir moon
      * > eli local moon
        """
        no file moon/CLAUDE.local.md, check the path
        """
