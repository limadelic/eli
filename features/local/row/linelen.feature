Feature: Linelen

  Rule: a row is short

    @local:local/row/rows/longrows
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

  Rule: a link counts by its label only

    @local:local/row/rows/links
    Scenario: a long target is not counted and a long label is cut
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: [xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx](https://example.com/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa)
        - sol: [xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx](https://example.com/moon)
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/linelen over 200 characters, cut 21
        """

  Rule: a nested row is not measured

    @local:local/row/rows/nested
    Scenario: a nested row over 200 characters is not reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: main lane
          - sol: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """
