Feature: Home

  Rule: a finding in a home agent shows its home path

    @local:pattern/home/homeagent @global:pattern/home/homeglobal
    Scenario: a home agent with no description shows its home path
      * > eli idol kent
        """
        ~/.claude/agents/kent.md:1 description missing
        """

    @local:pattern/idol/idolpath
    Scenario: a home agent at a config path with no description shows its home path
      * > mkdir -p ~/agents && printf -- '---\nname: kent\n---\n' > ~/agents/kent.md
      * > eli idol kent
        """
        ~/agents/kent.md:1 description missing
        """

  Rule: an idol agent in a home folder that has no file shows its home path

    @local:pattern/home/homegap
    Scenario: an empty home has no agent file
      * > eli idol kent
        """
        kent idol/agent has no file ~/.kent/kent.md
        """

    @local:pattern/home/homegap
    Scenario: a home that does not exist has no agent file
      * > HOME=$HOME/none eli idol kent
        """
        kent idol/agent has no file ~/.kent/kent.md
        """
