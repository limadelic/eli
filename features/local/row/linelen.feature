Feature: Linelen

  Rule: what shape a local has

    Scenario: a line of more than 200 characters is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word abcdef
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:7 local/linelen over 200 characters
        """

  Rule: local/linelen

    Scenario: a line of 200 characters is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word abcde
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

    Scenario: a link in a row counts only its label
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word wordx [moon notes](https://example.com/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa)
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a row of two lines counts in full
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word wor
          word word word word word word word word word word word wor
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/linelen over 200 characters
        """
