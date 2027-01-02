Feature: Global regions

  The global is ~/.claude/CLAUDE.md, and a region is a part of it under its own heading. Regions reports a required one that is missing, and a heading that is not in the regions of the .eli.yml.

  Rule: the global CLAUDE.md has the regions of the .eli.yml

    @global:regioncase
    Scenario: a heading in other case matches a required region
      * > cat ../.eli.yml
        """
        global:
          regions:
            Mars:
              required: true
        """
      * > cat ../CLAUDE.md
        """
        # MARS
        """
      * > eli global

    @global:regions
    Scenario: a heading that is not a region is reported
      * > cat ../.eli.yml
        """
        global:
          regions:
            Core rules:
              required: true
            Pro:
        """
      * > cat ../CLAUDE.md
        """
        # Core rules
        # Mars
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Mars is not a region
        """

    @global:regionmiss
    Scenario: a required region the file does not have is reported
      * > cat ../.eli.yml
        """
        global:
          regions:
            Mars:
              required: true
            Moon:
        """
      * > cat ../CLAUDE.md
        """
        # Moon
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:1 Mars is missing
        """

    @global:regiontext
    Scenario: bullets before the first heading are no region finding
      * > cat ../.eli.yml
        """
        global:
          regions:
            Mars:
        """
      * > cat ../CLAUDE.md
        """
        - a
        # Mars
        - b
        """
      * > eli global

    @global:regionnames
    Scenario: headings named like YAML values are no region finding
      * > cat ../.eli.yml
        """
        global:
          regions:
            1:
            true:
        """
      * > cat ../CLAUDE.md
        """
        # 1
        # true
        """
      * > eli global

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
