Feature: Global bullets

  Rule: the global CLAUDE.md bullets use one mark

    @global:mark
    Scenario: a bullet with another mark is reported
      * > cat ../CLAUDE.md
        """
        # Core rules
        - a
        * b
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Core rules mark * is not -
        """

    @global:many
    Scenario: a section with 8 bullets fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:9 Core rules bullets 8 > 7
        """

    @global:long
    Scenario: a bullet of 256 characters fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Core rules chars 256 > 255
        """
