Feature: Targets

  Rule: which files are linted

    Scenario: an agent is linted and an other md file beside it is skipped
      * > touch .eli.yml
        """
        """
      * > touch agents/x.md
        """
        ---
        description: Fixture.
        ---
        """
      * > touch notes/x.md
        """
        """
      * > eli .
        """
        agents/x.md:1 name missing
        """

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
