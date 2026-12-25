Feature: Keylen

  Rule: what a local must pass

    Scenario: a key of more than 3 words is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit code now: no exit-code steps
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/keylen key has more than 3 words
        """

  Rule: local/keylen

    Scenario: a key of three words is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit code: no exit-code steps
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a riley quote line with a colon is not a key
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Keep the main thing first, and the lanes second: it is the riley."
        - "Keep the main thing first, and the lanes second: it is the riley."

        ## Rules

        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """
