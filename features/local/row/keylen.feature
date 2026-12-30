Feature: Keylen

  Rule: a key is short

    @local:local/row/rows/longkey
    Scenario: a long key is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - error exit code now: no exit-code steps
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/keylen key has more than 3 words, use 3 or less
        """

    @local:local/row/rows/keylens
    Scenario: a long key with no date is reported at its line, a dated or split key is not
      * > cat CLAUDE.local.md
        """
        ## Rules

        - error exit code: no exit-code steps
        - dec 21 2025 kld now x: keep it
        - error exit code now: no exit-code steps
        - error exit
          code now: a
        - main lane here
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:5 local/keylen key has more than 3 words, use 3 or less
        $HOME/.claude/skills/CLAUDE.local.md:6 local/keyed must be "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:8 local/keyed must be "- <key>: <words>"
        """
