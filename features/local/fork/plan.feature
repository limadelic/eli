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
