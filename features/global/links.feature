Feature: Global links

  Rule: a relative link in the global CLAUDE.md is a file that exists

    @global:globallink
    Scenario: a link to a missing file is reported
      * > cat ../CLAUDE.md
        """
        # Core rules
        # Pro
        - See [moon](moon.md).
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Pro link moon.md is not there
        """
