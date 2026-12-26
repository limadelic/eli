Feature: Global shortcuts

  Rule: the Shortcuts section has at most 20 bullets

    @global:moon
    Scenario: Shortcuts with 21 bullets is reported
      * > eli global
        """
        ~/.claude/CLAUDE.md:22 Shortcuts bullets 21 > 20
        """

    @global:sol
    Scenario: Shortcuts with 20 bullets is silent
      * > eli global
        """
        """

  Rule: a heading that the shipped template does not list is silent

    @global:mars
    Scenario: an unlisted heading with few bullets is silent
      * > eli global
        """
        """
