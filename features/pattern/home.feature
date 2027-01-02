Feature: Home

  Rule: a finding in a home agent shows its home path

    @local:homeagent @global:homeglobal
    Scenario: a home agent with no description shows its home path
      * > eli idol kent
        """
        ~/.claude/agents/kent.md:1 description missing
        """

    @local:idolhome
    Scenario: a home agent at a config path with no description shows its home path
      * > cat agents/kent.md
        """
        ---
        name: kent
        ---
        """
      * > eli idol kent
        """
        ~/.claude/skills/agents/kent.md:1 description missing
        """

  Rule: an idol agent in a home folder that has no file shows its home path

    @local:homegap
    Scenario: an empty home has no agent file
      * > eli idol kent
        """
        kent idol/agent has no file ~/.kent/kent.md
        """

    @local:homegap
    Scenario: a home that does not exist has no agent file
      * > HOME=$HOME/none eli idol kent
        """
        kent idol/agent has no file ~/.kent/kent.md
        """
