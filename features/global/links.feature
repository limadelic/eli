@gem
Feature: Global links

  Rule: a relative link in the global CLAUDE.md is a file that exists

    Scenario: a link to a missing file fails
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        # Pro
        - See [moon](moon.md).
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Pro link moon.md is not there
        """

    Scenario: a link to a file that is there is clean
      * > touch ~/.claude/moon.md
        """
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        # Pro
        - See [moon](moon.md).
        """
      * > eli global
        """
        """

    Scenario: a web link is clean
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        # Pro
        - See [web](https://example.com/moon) and [mail](mailto:moon@example.com).
        """
      * > eli global
        """
        """
