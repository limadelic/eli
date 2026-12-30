Feature: Global bullets

  Rule: the global CLAUDE.md bullets use one mark

    @global:global/bullets/mark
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

    @global:global/bullets/many
    Scenario: a section with 8 bullets fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:9 Core rules bullets 8 > 7
        """

    @global:global/bullets/long
    Scenario: a bullet of 256 characters fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Core rules chars 256 > 255
        """

  Rule: the global CLAUDE.md bullets count per region and per chars

    @global:global/bullets/bulletmax
    Scenario: bullets at the max, per region and nested under one top give no finding
      * > eli global

    @global:global/bullets/bulletnohead
    Scenario: bullets with no heading give a finding with no region name
      * > eli global
        """
        ~/.claude/CLAUDE.md:8 bullets 8 > 7
        """
