Feature: Plan

  Plan checks a plan file: its sections Why, Steps and Done in that order, its bullets, and its length of 100 lines at most.

  Rule: a plan file is checked by the plan rules

    @local:plan
    Scenario: a clean plan is silent
      * > cat plans/mars/clean.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps
        - [ ] cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/clean.md

  Rule: a plan has the sections of plan.yml, each one time, in order

    @local:plan
    Scenario: a plan with no steps is reported
      * > cat plans/mars/missing.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Done
        - flags are gone
        """
      * > eli plans/mars/missing.md
        """
        plans/mars/missing.md:1 plan/shape a plan has no "## Steps"
        """

    @local:plan
    Scenario: a section that is not in plan.yml is reported
      * > cat plans/mars/unknown.md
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
      * > eli plans/mars/unknown.md
        """
        plans/mars/unknown.md:6 plan/shape "## Mars" is not a section, use "## Why", "## Steps" or "## Done"
        """

    @local:plan
    Scenario: steps before why is reported
      * > cat plans/mars/order.md
        """
        # Cut

        ## Steps
        - [ ] cut it

        ## Why
        - flags are noise

        ## Done
        - flags are gone
        """
      * > eli plans/mars/order.md
        """
        plans/mars/order.md:6 plan/shape "## Why" must be before "## Steps"
        """

    @local:plan
    Scenario: a why used two times is reported
      * > cat plans/mars/twice.md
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
      * > eli plans/mars/twice.md
        """
        plans/mars/twice.md:9 plan/shape "## Why" is already at line 3
        """

    @local:plan
    Scenario: a section with no rows is reported
      * > cat plans/mars/empty.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps

        ## Done
        - flags are gone
        """
      * > eli plans/mars/empty.md
        """
        plans/mars/empty.md:6 plan/shape "## Steps" is empty
        """

  Rule: plan bullets are limited by plan.yml, 200 characters each

    @local:plan
    Scenario: a why with a bullet over its limit is reported
      * > cat plans/mars/bullets.md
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
      * > eli plans/mars/bullets.md
        """
        plans/mars/bullets.md:7 plan/bullets over 3 bullets
        """

    @local:plan
    Scenario: a why row over 200 characters is reported
      * > cut -c 1-60 plans/mars/chars.md
        """
        # Cut

        ## Why
        - moon moon moon moon moon moon moon moon moon moon moon moo

        ## Steps
        - [ ] cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/chars.md
        """
        plans/mars/chars.md:4 plan/bullets over 200 characters, cut 1
        """

    @local:plan
    Scenario: a star bullet in why and done is reported
      * > cat plans/mars/mark.md
        """
        # Cut

        ## Why
        * flags are noise

        ## Steps
        - [ ] cut it

        ## Done
        * flags are gone
        """
      * > eli plans/mars/mark.md
        """
        plans/mars/mark.md:4 plan/bullets bullet * must be -
        plans/mars/mark.md:10 plan/bullets bullet * must be -
        """

    @local:plan
    Scenario: a star step with a checkbox is reported
      * > cat plans/mars/starstep.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps
        * [ ] cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/starstep.md
        """
        plans/mars/starstep.md:7 plan/bullets bullet * must be -
        """

  Rule: a step is a checkbox, `- [ ] ` or `- [x] ` and then text

    @local:plan
    Scenario: a step with no checkbox is reported
      * > cat plans/mars/box.md
        """
        # Cut

        ## Why
        - flags are noise

        ## Steps
        - cut it

        ## Done
        - flags are gone
        """
      * > eli plans/mars/box.md
        """
        plans/mars/box.md:7 plan/steps a step is a checkbox, use "- [ ] "
        """

  Rule: a plan has 100 lines or fewer

    @local:plan
    Scenario: a plan over 100 lines is reported
      * > grep -c '' plans/mars/long.md
        """
        101
        """
      * > eli plans/mars/long.md
        """
        plans/mars/long.md:101 plan/size lines 101 > 100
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

