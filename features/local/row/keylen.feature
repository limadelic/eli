Feature: Keylen

  Rule: a key is short

    @local:rows/longkey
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
