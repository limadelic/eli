Feature: Linelen

  Rule: what shape a local has

    Scenario: a line of more than 200 characters is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word abcd
        """
      * > eli local
        """
        CLAUDE.local.md:7 local/linelen over 200 characters
        """

  Rule: local/linelen

    Scenario: a line of 200 characters is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word abc
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a long riley line is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word abc"

        ## Rules

        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """
