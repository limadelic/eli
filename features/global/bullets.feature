@gem
Feature: Global bullets

  Rule: the global CLAUDE.md bullets follow the yaml

    Scenario: a bullet with another mark fails
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        - a
        * b
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Sol mark * is not -
        """

    Scenario: a region with 8 bullets fails on the 8th
      * > touch ~/.claude/CLAUDE.md
        """
        # Mars
        - a
        - b
        - c
        - d
        - e
        - f
        - g
        - h
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:9 Mars bullets 8 > 7
        """

    Scenario: a bullet of 256 chars fails
      * > touch ~/.claude/CLAUDE.md
        """
        # Moon
        - abcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdef
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Moon chars 256 > 255
        """

    Scenario: a global CLAUDE.md within the bullet limits is clean
      * > touch ~/.claude/CLAUDE.md
        """
        # Mars
        - a
        - abcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcde
        """
      * > eli global
        """
        """

    Scenario: bullets in fenced code are not bullets
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        ```
        - a
        * b
        ```
        """
      * > eli global
        """
        """
