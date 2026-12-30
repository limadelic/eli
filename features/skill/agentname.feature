Feature: Agent name

  Rule: an agent name has no colon

    @local:cli/run/agent/agentcolon
    Scenario: an agent name with a colon is reported
      * > cat agents/pluto.md
        """
        ---
        name: "mars:sol"
        description: Fixture.
        ---
        """
      * > eli agents
        """
        agents/pluto.md:2 name mars:sol has a colon
        """
