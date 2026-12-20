Feature: Target

  Rule: a missing path is reported

    Scenario: a missing file is reported
      * > eli nothere.md
        """
        no file nothere.md
        """

    Scenario: a missing file stops the check of the others
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: Fuck this
        """
      * > eli CLAUDE.local.md nothere.md
        """
        no file nothere.md
        """
