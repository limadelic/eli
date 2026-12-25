Feature: Cap

  Rule: what shape a local has

    Scenario: more than 10 todos is reported
      * > touch CLAUDE.local.md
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

    Scenario: more than 50 rules is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - rule 1: keep it small
        - rule 2: keep it small
        - rule 3: keep it small
        - rule 4: keep it small
        - rule 5: keep it small
        - rule 6: keep it small
        - rule 7: keep it small
        - rule 8: keep it small
        - rule 9: keep it small
        - rule 10: keep it small
        - rule 11: keep it small
        - rule 12: keep it small
        - rule 13: keep it small
        - rule 14: keep it small
        - rule 15: keep it small
        - rule 16: keep it small
        - rule 17: keep it small
        - rule 18: keep it small
        - rule 19: keep it small
        - rule 20: keep it small
        - rule 21: keep it small
        - rule 22: keep it small
        - rule 23: keep it small
        - rule 24: keep it small
        - rule 25: keep it small
        - rule 26: keep it small
        - rule 27: keep it small
        - rule 28: keep it small
        - rule 29: keep it small
        - rule 30: keep it small
        - rule 31: keep it small
        - rule 32: keep it small
        - rule 33: keep it small
        - rule 34: keep it small
        - rule 35: keep it small
        - rule 36: keep it small
        - rule 37: keep it small
        - rule 38: keep it small
        - rule 39: keep it small
        - rule 40: keep it small
        - rule 41: keep it small
        - rule 42: keep it small
        - rule 43: keep it small
        - rule 44: keep it small
        - rule 45: keep it small
        - rule 46: keep it small
        - rule 47: keep it small
        - rule 48: keep it small
        - rule 49: keep it small
        - rule 50: keep it small
        - rule 51: keep it small
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:57 local/cap over 50 rules
        """

  Rule: local/cap

    Scenario: exactly 10 todos is clean
      * > touch CLAUDE.local.md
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

        ## Rules

        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: exactly 50 rules is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - rule 1: keep it small
        - rule 2: keep it small
        - rule 3: keep it small
        - rule 4: keep it small
        - rule 5: keep it small
        - rule 6: keep it small
        - rule 7: keep it small
        - rule 8: keep it small
        - rule 9: keep it small
        - rule 10: keep it small
        - rule 11: keep it small
        - rule 12: keep it small
        - rule 13: keep it small
        - rule 14: keep it small
        - rule 15: keep it small
        - rule 16: keep it small
        - rule 17: keep it small
        - rule 18: keep it small
        - rule 19: keep it small
        - rule 20: keep it small
        - rule 21: keep it small
        - rule 22: keep it small
        - rule 23: keep it small
        - rule 24: keep it small
        - rule 25: keep it small
        - rule 26: keep it small
        - rule 27: keep it small
        - rule 28: keep it small
        - rule 29: keep it small
        - rule 30: keep it small
        - rule 31: keep it small
        - rule 32: keep it small
        - rule 33: keep it small
        - rule 34: keep it small
        - rule 35: keep it small
        - rule 36: keep it small
        - rule 37: keep it small
        - rule 38: keep it small
        - rule 39: keep it small
        - rule 40: keep it small
        - rule 41: keep it small
        - rule 42: keep it small
        - rule 43: keep it small
        - rule 44: keep it small
        - rule 45: keep it small
        - rule 46: keep it small
        - rule 47: keep it small
        - rule 48: keep it small
        - rule 49: keep it small
        - rule 50: keep it small
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a row with * does not count in the todos
      * > touch CLAUDE.local.md
        """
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
        * todo 11: write a cuke
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:13 bullet * > -
        """

    Scenario: a nested row does not count in the rules
      * > touch CLAUDE.local.md
        """
        ## Rules

        - rule 1: keep it small
        - rule 2: keep it small
        - rule 3: keep it small
        - rule 4: keep it small
        - rule 5: keep it small
        - rule 6: keep it small
        - rule 7: keep it small
        - rule 8: keep it small
        - rule 9: keep it small
        - rule 10: keep it small
        - rule 11: keep it small
        - rule 12: keep it small
        - rule 13: keep it small
        - rule 14: keep it small
        - rule 15: keep it small
        - rule 16: keep it small
        - rule 17: keep it small
        - rule 18: keep it small
        - rule 19: keep it small
        - rule 20: keep it small
        - rule 21: keep it small
        - rule 22: keep it small
        - rule 23: keep it small
        - rule 24: keep it small
        - rule 25: keep it small
          - nested: a sub row
        - rule 26: keep it small
        - rule 27: keep it small
        - rule 28: keep it small
        - rule 29: keep it small
        - rule 30: keep it small
        - rule 31: keep it small
        - rule 32: keep it small
        - rule 33: keep it small
        - rule 34: keep it small
        - rule 35: keep it small
        - rule 36: keep it small
        - rule 37: keep it small
        - rule 38: keep it small
        - rule 39: keep it small
        - rule 40: keep it small
        - rule 41: keep it small
        - rule 42: keep it small
        - rule 43: keep it small
        - rule 44: keep it small
        - rule 45: keep it small
        - rule 46: keep it small
        - rule 47: keep it small
        - rule 48: keep it small
        - rule 49: keep it small
        - rule 50: keep it small
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a row in a fence does not count
      * > touch CLAUDE.local.md
        """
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

        ```
        - todo 11: in a fence
        - todo 12: in a fence
        ```
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a bare dash row counts in the todos
      * > touch CLAUDE.local.md
        """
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
        -
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:13 local/cap over 10 todos
        CLAUDE.local.md:13 local/keyed must be "- <key>: <words>"
        """
