Feature: Rows

  Rows checks the rows of a local: a section with bullets is a list, and each block under Todo, Rules and Plans is a row. A local obeys the md rules, and a ruling has a key and words.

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

  Rule: under Todo, Rules and Plans each block is a row

    @local:prose
    Scenario: a block that is not a row is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
          - pluto: nested

        main lane here

        | key | words |
        |-----|-------|

        ```
        - mars: in code
        ```
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:6 local/list "Rules" is a list, this line is not an item
        $HOME/.claude/skills/CLAUDE.local.md:8 local/list "Rules" is a list, this line is not an item
        $HOME/.claude/skills/CLAUDE.local.md:11 local/list "Rules" is a list, this line is not an item
        """

    @local:wrapped
    Scenario: a wrapped row is one row
      * > cat CLAUDE.local.md
        """
        ## Rules

        - saturn: shipped
          on 2026-12-08
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date, cut it
        """

    @local:starmoon
    Scenario: a star row with no key in Todo is reported
      * > cat CLAUDE.local.md
        """
        ## Todo

        * moon
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet * must be -
        $HOME/.claude/skills/CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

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

  Rule: a local obeys the md rules

    @local:star
    Scenario: a star bullet in a local is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        * moon: main lane
        - mars: second lane
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet * must be -
        """

    @local:numbered
    Scenario: a numbered bullet in todo is reported
      * > cat CLAUDE.local.md
        """
        ## Todo

        1. mars: moon
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet 1. must be -
        """
