Feature: List

  Rule: a section with bullets is a list, each line is an item

    @local:planprose
    Scenario: a paragraph under plans is reported
      * > cat CLAUDE.local.md
        """
        ## Plans

        main lane here
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/list "Plans" is a list, this line is not an item
        """

    @local:cardprose
    Scenario: a paragraph under cards is reported
      * > cat CLAUDE.local.md
        """
        ## Cards

        main lane here
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/list "Cards" is a list, this line is not an item
        """

    @local:todoprose
    Scenario: a paragraph under todo is reported and no keyed row
      * > cat CLAUDE.local.md
        """
        ## Todo

        - moon: main lane

        main lane here
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:5 local/list "Todo" is a list, this line is not an item
        """

    @local:todoblocks
    Scenario: every paragraph of a todo item is reported
      * > cat CLAUDE.local.md
        """
        ## Todo

        - ok: one

          para A

          para B
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:5 local/list "Todo" is a list, this line is not an item
        $HOME/.claude/skills/CLAUDE.local.md:7 local/list "Todo" is a list, this line is not an item
        """

    @local:todoafter
    Scenario: a paragraph after a nested item of a todo item is reported
      * > cat CLAUDE.local.md
        """
        ## Todo

        - ok: one
          - nested

          para after
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:6 local/list "Todo" is a list, this line is not an item
        """

    @local:rileyprose
    Scenario: free text under riley is not reported
      * > cat CLAUDE.local.md
        """
        ## Riley

        Get ready, free text here.
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md is clean
        """
