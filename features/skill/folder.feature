Feature: Folder

  Rule: an agent is checked from its own folder

    @local:cli/files/agentfolder
    Scenario: the agents folder is the target
      * > cd agents
      * > eli .
        """
        mars.md:1 name missing
        """
