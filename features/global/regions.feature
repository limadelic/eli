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
