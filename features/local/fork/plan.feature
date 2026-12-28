Feature: Fork plan

  Rule: a plan file is linted with the plan kind

    @local:cleanplan
    Scenario: a clean plan prints nothing
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps
        - [ ] cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md

  Rule: a plan has the sections of plan.yml, each one time, in order

    @local:planmissing
    Scenario: a plan with no steps is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:1 plan/shape a plan has no "## Steps"
        """

    @local:planunknown
    Scenario: a section that is not in plan.yml is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Mars
        - moon

        ## Steps
        - [ ] cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:6 plan/shape "## Mars" is not a section, use "## Why", "## Steps" or "## Done"
        """

    @local:planorder
    Scenario: steps before why is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Steps
        - [ ] cut it

        ## Why
        - flags are noise

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:6 plan/shape "## Why" must be before "## Steps"
        """

    @local:plantwice
    Scenario: a why used two times is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps
        - [ ] cut it

        ## Why
        - flags are back

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:9 plan/shape "## Why" is already at line 3
        """

    @local:planempty
    Scenario: a section with no rows is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:6 plan/shape "## Steps" is empty
        """

  Rule: a plan has at most the bullets of plan.yml, each 200 characters or fewer

    @local:planbullets
    Scenario: a fourth bullet in why is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - moon
        - sol
        - mars
        - venus

        ## Steps
        - [ ] cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:7 plan/bullets over 3 bullets
        """

    @local:planchars
    Scenario: a why row of 201 characters is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon moon x

        ## Steps
        - [ ] cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:4 plan/bullets over 200 characters, cut 1
        """

    @local:planmark
    Scenario: a star bullet in why and done is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        * flags are noise

        ## Steps
        - [ ] cut it

        ## Done
        * flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:4 plan/bullets bullet * must be -
        plans/mars/cut.md:10 plan/bullets bullet * must be -
        """

  Rule: a step is a checkbox, `- [ ] ` or `- [x] ` and then text

    @local:planbox
    Scenario: a step with no checkbox is reported
      * > cat plans/mars/cut.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps
        - cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:7 plan/steps a step is a checkbox, use "- [ ] "
        """

  Rule: a plan has 100 lines or fewer

    @local:planlong
    Scenario: a plan of 101 lines is reported
      * > eli plans/mars/cut.md
        """
        plans/mars/cut.md:101 plan/size lines 101 > 100
        """

  Rule: a plan file in the plans of its fork has a Plans row

    @local:orphan
    Scenario: a plan file with no row is reported on the local
      * > cat CLAUDE.local.mars.md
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
        CLAUDE.local.mars.md:4 local/plans plans/mars/old.md has no Plans row
        """
