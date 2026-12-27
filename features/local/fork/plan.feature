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
