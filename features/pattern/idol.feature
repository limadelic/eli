Feature: Idol

  Rule: an idol has a CLAUDE.md and an agent file

    @local:pattern/idol/idolmars
    Scenario: an idol with no files is reported
      * > cat mars/notes.md
        """
        # Mars
        """
      * > eli idol mars
        """
        mars idol/claude has no file CLAUDE.md
        mars idol/agent has no file .claude/agents/mars.md
        """

  Rule: a pattern file is linted by the rules of its slot

    @local:pattern/idol/idolsol
    Scenario: an agent at another path is linted as an agent
      * > cat mars/sol/mars.md
        """
        ---
        name: mars
        ---
        # Mars
        """
      * > eli idol mars
        """
        mars/sol/mars.md:1 description missing
        """

  Rule: an idol of the config shows its agent path when the agent is missing

    @local:pattern/idol/idolpath
    Scenario: a missing agent at a config path is shown with that path
      * > eli idol kent
        """
        kent idol/agent has no file ~/agents/kent.md
        """
