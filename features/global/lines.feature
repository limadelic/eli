Feature: Global lines

  Lines checks the length of the global CLAUDE.md: 200 lines at most, or the limit that the .eli.yml sets.

  Rule: the global CLAUDE.md has 200 lines at most

    @bigglobal
    Scenario: a global CLAUDE.md over the limit of lines fails
      * > grep -c '' ../CLAUDE.md
        """
        201
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:201 lines 201 > 200
        """

    Scenario: an empty global CLAUDE.md has nothing to check
      * > touch ../CLAUDE.md
      * > eli global
        """
        nothing to check in ~/.claude/CLAUDE.md
        """

  Rule: the global CLAUDE.md has the lines of the .eli.yml

    @global:linesmax
    Scenario: a global CLAUDE.md at the limit of the .eli.yml is silent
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

    @global:linesover
    Scenario: a global CLAUDE.md one line over the limit of the .eli.yml fails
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

  Rule: no global CLAUDE.md is an error

    Scenario: no global CLAUDE.md is an error
      * > ls -a ..
        """
        .
        ..
        skills
        """
      * > eli global
        """
        no global yet, write your rules in ~/.claude/CLAUDE.md
        """
