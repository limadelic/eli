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

  Rule: the global CLAUDE.md bullets count per region and per chars

    @global:bulletmax
    Scenario: bullets at the max, per region and nested under one top give no finding
      * > grep -n "#" ../CLAUDE.md
        """
        1:# Mars
        9:# Moon
        17:# Pluto
        """
      * > grep -c '^- ' ../CLAUDE.md
        """
        15
        """
      * > eli global

    @global:bulletnohead
    Scenario: bullets with no heading give a finding with no region name
      * > eli global
        """
        ~/.claude/CLAUDE.md:8 bullets 8 > 7
        """

  Rule: a region with its own bullets is a list, each block is an item

    @global:marsprose
    Scenario: a paragraph under a region with its own bullets is reported
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Mars is a list, this line is not an item
        """

    @global:marsreq
    Scenario: a paragraph under a region with no bullets is silent
      * > cat ../.eli.yml
        """
        global:
          regions:
            Mars:
              required: true
        """
      * > cat ../CLAUDE.md
        """
        # Mars

        A paragraph here.
        """
      * > eli global
