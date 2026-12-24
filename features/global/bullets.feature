@gem
Feature: Global bullets

  Rule: the global CLAUDE.md bullets follow the yaml

    Scenario: a bullet with another mark fails
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        - a
        * b
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Core rules mark * is not -
        """

    Scenario: a region with 8 bullets fails on the 8th
      * > touch ~/.claude/CLAUDE.md
        """
        # Pro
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
        ~/.claude/CLAUDE.md:9 Pro bullets 8 > 7
        """

    Scenario: a bullet of 256 chars fails
      * > touch ~/.claude/CLAUDE.md
        """
        # Pro
        - abcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdef
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Pro chars 256 > 255
        """

    Scenario: a global CLAUDE.md within the bullet limits is clean
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        - a
        - abcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcde
        """
      * > eli global
        """
        """

    Scenario: bullets in fenced code are not bullets
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        ```
        - a
        * b
        ```
        """
      * > eli global
        """
        """
