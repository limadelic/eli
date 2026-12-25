Feature: Keylen

  Rule: a key has at most 3 words

    @local:longkey
    Scenario: a key of more than 3 words is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - error exit code now: no exit-code steps
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/keylen key has more than 3 words
        """
