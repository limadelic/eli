Feature: Linelen

  Rule: a row is short

    @local:rowlimit
    Scenario: a long row is reported
      * > cat .eli.yml
        """
        local:
          Rules:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: word word word word word word word word word
        - sol: word word word word word word
          word word word
        - moon: main lane
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 40 characters, cut 9
        $HOME/.claude/skills/CLAUDE.local.md:4 local/linelen over 40 characters, cut 9
        """

    @local:rowdefault
    Scenario: with no local key a row over 200 characters is reported
      * > grep -c '.\{201\}' CLAUDE.local.md
        """
        1
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 200 characters, cut 4
        """

  Rule: a link counts by its label only

    @local:linklimit
    Scenario: a long target is not counted and a long label is cut
      * > cat .eli.yml
        """
        local:
          Rules:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: [xxxxxxxxxx](https://example.com/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa)
        - sol: [xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx](https://example.com/moon)
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/linelen over 40 characters, cut 5
        """

  Rule: a nested row is not measured

    @local:nestlimit
    Scenario: a nested row over the limit is not reported
      * > cat .eli.yml
        """
        local:
          Rules:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: main lane
          - sol: xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

    @local:starlong
    Scenario: a star row over the limit is reported
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 bullet * must be -
        CLAUDE.local.md:3 local/linelen over 200 characters, cut 4
        """
