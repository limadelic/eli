Feature: Fork plans

  Rule: Plans comes right after Riley

    @local:local/fork/plans/lateplans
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

    @local:local/fork/plans/plans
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

    @local:local/fork/plans/farplans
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

    @local:local/fork/plans/commaplans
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

    @local:local/fork/plans/lengthy
    Scenario: a plan with a name too long is reported
      * > cat CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut [cut]."

        ## Plans
        - cut: plans/mars/marsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmars.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/linelen over 200 characters, cut 119
        CLAUDE.local.mars.md:5 local/plans cut has no file plans/mars/marsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmarsmars.md
        """
