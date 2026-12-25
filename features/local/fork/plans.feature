Feature: Fork plans

  Rule: a fork local can have "## Plans" right after "## Riley"

    Scenario: plans right after the riley are clean
      * > touch plans/mars/cut.md
        """
        # Cut
        """
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags."

        ## Plans
        - cut: plans/mars/cut.md

        ## Todo
        - flags: cut them
        """
      * > eli CLAUDE.local.mars.md
        """
        """

    Scenario: plans that are not right after the riley are reported
      * > touch plans/mars/cut.md
        """
        # Cut
        """
      * > touch CLAUDE.local.mars.md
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

    Scenario: plans in a core are reported
      * > touch CLAUDE.local.md
        """
        ## Riley
        - "Cut the flags."

        ## Plans
        - cut: plans/moon/cut.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/shape "## Plans" is not a section, use "## Locals", "## Riley", "## Todo" or "## Rules"
        """

  Rule: each plan mark has a plan, and each plan has a file in the plans folder of the fork

    Scenario: a plan mark with a plan file is clean
      * > touch plans/mars/cut.md
        """
        # Cut
        """
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/mars/cut.md

        ## Todo
        - flags: cut them [cut]
        """
      * > eli CLAUDE.local.mars.md
        """
        """

    Scenario Outline: a plan mark with no plans row is reported
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "<riley>"

        ## Todo
        - flags: <todo>
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:<line> local/plans [cut] has no plan
        """

      Examples:
        | riley                | todo           | line |
        | Cut the flags [cut]. | cut them       | 2    |
        | Cut the flags.       | cut them [cut] | 5    |

    Scenario: a plan with no file is reported
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/mars/cut.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/plans cut has no file plans/mars/cut.md
        """

    Scenario: a plan outside the plans folder of the fork is reported
      * > touch plans/sol/cut.md
        """
        # Cut
        """
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/sol/cut.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/plans cut is not in plans/mars/
        """

    Scenario: a plan path that climbs out of the plans folder is reported
      * > touch plans/sol/cut.md
        """
        # Cut
        """
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/mars/../sol/cut.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/plans cut is not in plans/mars/
        """

    Scenario: a plan path that is a folder is reported
      * > touch plans/mars/cut.md
        """
        # Cut
        """
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/mars/
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/plans cut has no file plans/mars/
        """

    Scenario: a plan path the file system cannot stat is reported as no file
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/mars/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/plans cut has no file plans/mars/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.md
        """

    Scenario: a dotted fork name keeps its plans folder
      * > touch plans/a.b/cut.md
        """
        # Cut
        """
      * > touch CLAUDE.local.a.b.md
        """
        ## Riley
        - "Cut the flags [cut]."

        ## Plans
        - cut: plans/a.b/cut.md
        """
      * > eli CLAUDE.local.a.b.md
        """
        """

    Scenario: a mark right after the dash of a todo row is a plan mark
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags."

        ## Todo
        - [cut] flags: cut them
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:5 local/plans [cut] has no plan
        """

    Scenario: a checkbox in the todo is not a plan mark
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags."

        ## Todo
        - [x] ship: it
        """
      * > eli CLAUDE.local.mars.md
        """
        """

    Scenario: a link in the todo is not a plan mark
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Cut the flags."

        ## Todo
        - read: [cut](https://x.y/cut)
        """
      * > eli CLAUDE.local.mars.md
        """
        """
