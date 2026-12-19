Feature: Dupkey

  Rule: local/dupkey

    Scenario: a repeated two-word key hits at the second line
      * > touch CLAUDE.local.md
        """
        # Lanes

        - error exit: no exit-code steps

        ## Notes

        - error exit: again
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:7 local/dupkey repeats key error exit
        """

    Scenario: distinct two-word keys are clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit: a
        - error code: b
        """
      * > eli CLAUDE.local.md
        """
        """
