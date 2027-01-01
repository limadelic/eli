Feature: Global shortcuts

  Rule: the Shortcuts section has at most 20 bullets

    @global:over
    Scenario: Shortcuts with 21 bullets is reported
      * > grep -c '^- ' ../CLAUDE.md
        """
        21
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:22 Shortcuts bullets 21 > 20
        """

    @global:full
    Scenario: Shortcuts with 20 bullets is silent
      * > grep -c '^- ' ../CLAUDE.md
        """
        20
        """
      * > eli global

  Rule: the Shortcuts section is a list, each block is an item

    @global:shortprose
    Scenario: a paragraph under Shortcuts is reported
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Shortcuts is a list, this line is not an item
        """

  Rule: a heading that the shipped template does not list is silent

    @global:keys
    Scenario: a global key other than regions keeps the Shortcuts region
      * > cat ../.eli.yml
        """
        global:
          lines: 150
        """
      * > eli global

    @global:open
    Scenario: an unlisted heading with few bullets is silent
      * > cat ../CLAUDE.md
        """
        # Mars
        - a
        """
      * > eli global

    @global:unlisted
    Scenario: an unlisted heading with a paragraph is silent
      * > cat ../CLAUDE.md
        """
        # Pluto

        A paragraph here.
        """
      * > eli global
