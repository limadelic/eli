Feature: Linelen

  Rule: a row is short

    @local:rows/longrows
    Scenario: a long row is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word
        - sol: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word
          word word word word word word word word word word word
        - moon: main lane
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 200 characters, cut 4
        $HOME/.claude/skills/CLAUDE.local.md:4 local/linelen over 200 characters, cut 4
        """
