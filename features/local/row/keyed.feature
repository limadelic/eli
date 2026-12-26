Feature: Keyed

  Rule: a ruling has a key and words

    @local:nokeys
    Scenario: a ruling with no key or no words is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        - main lane here
        - error exit:
        -
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:5 local/keyed must be "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:6 local/keyed must be "- <key>: <words>"
        """
