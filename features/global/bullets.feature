Feature: Bullets

  Bullets checks the bullets of the global CLAUDE.md: one mark, a limit per region and per characters, a list under a region, and the Shortcuts section.

  Rule: the Shortcuts section has at most 20 bullets

    @global:full
    Scenario: Shortcuts with 20 bullets is silent
      * > grep -c '^- ' ../CLAUDE.md
        """
        20
        """
      * > eli global

    @global:over
    Scenario: Shortcuts one bullet over the limit is reported
      * > grep -c '^- ' ../CLAUDE.md
        """
        21
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:22 Shortcuts bullets 21 > 20
        """

  Rule: a region's bullets form a list; each block is an item

    @global:marsprose
    Scenario: a paragraph under a region with its own bullets is reported
      * > cat ../CLAUDE.md
        """
        # Mars
        
        A paragraph here.
        """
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

  Rule: the global CLAUDE.md bullets count per region and per chars

    @global:bulletmax
    Scenario: bullets at the limit, per region and nested under one top are silent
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
      * > cut -c 1-60 ../CLAUDE.md
        """
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        # Venus
        - aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa
        """


      * > eli global
        """
        ~/.claude/CLAUDE.md:8 bullets 8 > 7
        """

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
    Scenario: a section over the limit of bullets fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:9 Core rules bullets 8 > 7
        """

    @global:long
    Scenario: a bullet over the limit of characters fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Core rules chars 256 > 255
        """

  Rule: the Shortcuts section is a list, each block is an item

    @global:shortprose
    Scenario: a paragraph under Shortcuts is reported
      * > cat ../CLAUDE.md
        """
        # Shortcuts
        
        A paragraph here.
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Shortcuts is a list, this line is not an item
        """

  Rule: a region in the .eli.yml can set its own bullet limit

    @global:regionmax
    Scenario: a region over its own limit is reported
      * > cat ../.eli.yml
        """
        global:
          regions:
            Moon:
              bullets:
                max: 2
        """
      * > cat ../CLAUDE.md
        """
        # Moon
        - a
        - b
        - c
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:4 Moon bullets 3 > 2
        """
