@gem
Feature: Riley

  Rule: a riley has no cap

    Scenario: a riley with 8 rows is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "one"
        - "two"
        - "three"
        - "four"
        - "five"
        - "six"
        - "seven"
        - "eight"
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md is clean
        """
