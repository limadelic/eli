Feature: Global strict

  Rule: a region in the .eli.yml can set its own bullet max

    @global:global/regions/regionmax
    Scenario: a region over its own max is reported
      * > cat ../.eli.yml
        """
        global:
          regions:
            Moon:
              bullets: { max: 2 }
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
