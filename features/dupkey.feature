Feature: Dupkey

  Rule: local/dupkey

    Scenario: a key repeated in another section hits at the second line
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: main lane

        ## Notes

        - dude: again
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:7 local/dupkey repeats key dude
        """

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

    Scenario: distinct keys are clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: main lane
        - walter: ls lane
        - donny: owner lane
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: distinct two-word keys are clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - error exit: a
        - error code: b
        """
      * > eli CLAUDE.local.md
        """
        """
