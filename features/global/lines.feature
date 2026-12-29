Feature: Global lines

  Rule: the global CLAUDE.md has 200 lines at most

    @bigglobal
    Scenario: a global CLAUDE.md of 201 lines fails
      * > eli global
        """
        ~/.claude/CLAUDE.md:201 lines 201 > 200
        """

    Scenario: no global CLAUDE.md is an error
      * > eli global
        """
        no global yet, write your rules in ~/.claude/CLAUDE.md
        """

  Rule: the global CLAUDE.md has the lines of the .eli.yml

    @global:global/lines/linesmax
    Scenario: a global CLAUDE.md at the max of the .eli.yml gives nothing
      * > cat ../.eli.yml
        """
        global:
          lines: 3
        """
      * > cat ../CLAUDE.md
        """
        # Core rules
        - a
        - b
        """
      * > eli global

    @global:global/lines/linesover
    Scenario: a global CLAUDE.md one line over the max of the .eli.yml fails
      * > cat ../.eli.yml
        """
        global:
          lines: 3
        """
      * > cat ../CLAUDE.md
        """
        # Core rules
        - a
        - b
        - c
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:4 lines 4 > 3
        """
