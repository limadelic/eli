Feature: Idol

  An idol is a folder with a CLAUDE.md, and an agent file named after the folder. Idol reports each one that is missing, and checks the others by their rules.

  Rule: an idol with its files is silent

    @local:idolfull
    Scenario: an idol with its CLAUDE.md and agent is silent
      * > ls mars
        """
        CLAUDE.md
        """
      * > ls mars/.claude/agents
        """
        mars.md
        """
      * > cat mars/CLAUDE.md
        """
        - See [mars](.claude/agents/mars.md).
        """
      * > eli idol mars

    @local:idolagent
    Scenario: an idol with only its agent is missing its CLAUDE.md
      * > ls mars/.claude/agents
        """
        mars.md
        """
      * > eli idol mars
        """
        mars idol/claude has no file CLAUDE.md
        """

    @local:idolclaude
    Scenario: an idol with only its CLAUDE.md is missing its agent
      * > ls mars
        """
        CLAUDE.md
        """
      * > eli idol mars
        """
        mars idol/agent has no file .claude/agents/mars.md
        """

  Rule: a pattern file is checked by the rules of its slot

    @local:idolsol
    Scenario: an agent at another path is checked as an agent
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

  Rule: a finding in a home agent shows its home path

    @local:homeagent @global:homeglobal
    Scenario: a home agent with no description shows its home path
      * > ls -a $HOME/.claude/agents
        """
        .
        ..
        kent.md
        """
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

  Rule: a missing idol agent at a config path shows that path

    @local:idolpath
    Scenario: a missing agent at a config path is shown with that path
      * > cat .eli.yml
        """
        patterns:
          idol:
            claude: CLAUDE.md
            agent: ~/agents/{name}.md
        """
      * > eli idol kent
        """
        kent idol/agent has no file ~/agents/kent.md
        """

  Rule: an idol has a CLAUDE.md and an agent file

    @local:idolmars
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

  Rule: a missing idol agent in a home shows its home path

    @local:homegap
    Scenario: an empty home has no agent file
      * > ls
        """
        kent
        """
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
