Feature: Obey

  Rule: a local obeys the md rules

    Scenario: a local obeys the md rules
      * > touch CLAUDE.local.md
        """
        ## Rules

        * moon: main lane
        - mars: second lane
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet * > -
        """

    Scenario: the config does not reach a local
      * > touch .eli.yml
        """
        steps: 1
        step: 10
        bullet: "*"
        """
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane for the moon work
        - mars: second lane
        """
      * > eli CLAUDE.local.md
        """
        """
