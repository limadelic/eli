@gem
Feature: Global regions

  Rule: the global CLAUDE.md has the regions of the .eli.yml

  Background:
    * > touch ~/.claude/.eli.yml
      """
      global:
        regions:
          Core rules: { required: true }
          KLD is always on:
          Dudes:
          Projects:
          Delegate like a boss (abide):
          Baby steps:
          Haiku:
          Shortcuts: { bullets: { max: 20 } }
          Pro:
          Perms:
          Git:
          Plan mode:
          Wispr:
          Compact instructions:
      """

    Scenario: a heading that is not a region fails
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        # Mars
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Mars is not a region
        """

    Scenario: a global CLAUDE.md without Core rules fails
      * > touch ~/.claude/CLAUDE.md
        """
        # Pro
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:1 Core rules is missing
        """

    Scenario: a heading in capitals is good
      * > touch ~/.claude/CLAUDE.md
        """
        # CORE RULES
        """
      * > eli global
        """
        """

    Scenario: Shortcuts with 8 bullets is clean
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        # Shortcuts
        - a
        - b
        - c
        - d
        - e
        - f
        - g
        - h
        """
      * > eli global
        """
        """

    Scenario: Shortcuts with 21 bullets fails on the 21st
      * > touch ~/.claude/CLAUDE.md
        """
        # Core rules
        # Shortcuts
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        - a
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:23 Shortcuts bullets 21 > 20
        """
