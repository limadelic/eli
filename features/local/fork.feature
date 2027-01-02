Feature: Local fork

  Fork checks the local of a fork: it starts with Riley, has no Locals, and each plan has a mark and a file. A plan path is read from the folder of the local.

  Rule: eli local fork checks the local of the fork

    @local:forkmars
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

  Rule: Plans comes right after Riley

    @local:lateplans
    Scenario: plans that are not right after the riley are reported
      * > cat plans/mars/cut.md
        """
        # Cut
        """
      * > cat CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags."

        ## Todo
        - flags: cut them

        ## Plans
        - cut: plans/mars/cut.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:7 local/shape "## Plans" must come right after "## Riley"
        """

  Rule: each plan mark has a plan, and each plan has a file

    @local:plans
    Scenario: a mark with no plan and a plan with no file are reported
      * > cat plans/mars/cut.md
        """
        # Cut
        """
      * > cat CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/mars/cut.md
        - trim: plans/mars/trim.md

        ## Todo
        - flags: cut them [cut]
        - [wax] floor: wax it
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:6 local/plans trim has no file plans/mars/trim.md
        CLAUDE.local.mars.md:10 local/plans [wax] has no plan
        """

  Rule: a plan path is read from the folder of the local

    @local:farplans
    Scenario: a plan beside the local is found from another folder
      * > cat mars/plans/moon/cut.md
        """
        # Cut
        """
      * > cat mars/CLAUDE.local.moon.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/moon/cut.md

        ## Todo
        - flags: cut them [cut]
        """
      * > eli local mars/CLAUDE.local.moon.md

  Rule: a plan row may say what the plan is before its path

    @local:commaplans
    Scenario: the path is read after the last comma of a plan row
      * > cat plans/mars/cut.md
        """
        # Cut
        """
      * > cat CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: what it is, plans/mars/cut.md
        - trim: what it is, plans/mars/gone.md

        ## Todo
        - flags: cut them [cut]
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:6 local/plans trim has no file plans/mars/gone.md
        """

  Rule: a plan name too long for the file system is reported

    @local:lengthy
    Scenario: a plan with a name too long is reported
      * > cut -c 1-60 CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut [cut]."

        ## Plans
        - cut: plans/mars/marsmarsmarsmarsmarsmarsmarsmarsmarsmarsma
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/linelen over 200 characters, cut 119
        CLAUDE.local.mars.md:5 local/plans cut has a name too long for a file
        """
