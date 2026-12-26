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
