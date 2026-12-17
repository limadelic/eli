Feature: Keylen

  Rule: local/keylen

    Scenario: a key of four words hits, a key of three words is clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - error exit code now: no exit-code steps
        - error exit: no exit-code steps
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keylen key has more than 3 words
        """

    Scenario: a riley quote line with a colon is not a key
      * > touch CLAUDE.local.md
        """
        # Lanes

        ## Riley

        - "Keep the main thing first, and the lanes second: it is the riley."
        - "Keep the main thing first, and the lanes second: it is the riley."
        """
      * > eli CLAUDE.local.md
        """
        """
