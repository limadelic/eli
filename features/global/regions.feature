Feature: Global regions

  Rule: the global CLAUDE.md has the regions of the .eli.yml

    @global:regions
    Scenario: a heading that is not a region is reported
      * > cat ../.eli.yml
        """
        global:
          regions:
            Core rules: { required: true }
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
            Mars: { required: true }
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

    @global:regioncase
    Scenario: a heading in other case matches a required region
      * > cat ../.eli.yml
        """
        global:
          regions:
            Mars: { required: true }
        """
      * > cat ../CLAUDE.md
        """
        # MARS
        """
      * > eli global
        """
        """

    @global:regiontext
    Scenario: bullets before the first heading are no region fault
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
        """
        """

    @global:regionnames
    Scenario: headings named 1 and true are no region fault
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
        """
        """
