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

    Scenario: all missing files are reported in one stop
      * > eli --config nope.yml nothere.md
        """
        no file nope.yml
        no file nothere.md
        """

    Scenario: an unreadable file is reported on stderr
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > chmod 000 CLAUDE.local.md
      * > eli CLAUDE.local.md 2>&1 >/dev/null
        """
        CLAUDE.local.md cannot be read
        """
