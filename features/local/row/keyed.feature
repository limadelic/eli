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
