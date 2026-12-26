Feature: Cap

  Rule: a local has at most 10 todos

    @local:lines/manytodos
    Scenario: more than 10 todos is reported
      * > cat CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Todo

        - todo 1: write a cuke
        - todo 2: write a cuke
        - todo 3: write a cuke
        - todo 4: write a cuke
        - todo 5: write a cuke
        - todo 6: write a cuke
        - todo 7: write a cuke
        - todo 8: write a cuke
        - todo 9: write a cuke
        - todo 10: write a cuke
        - todo 11: write a cuke

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:17 local/cap over 10 todos
        """
