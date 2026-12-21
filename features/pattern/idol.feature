Feature: Idol

  Rule: an idol has a CLAUDE.md and an agent in the home silos

    Background:
      * > touch kent/CLAUDE.md
        """
        # Kent
        """

    Scenario: an idol with all its files is clean
      * > touch ~/dude/silos/kent/.claude/agents/kent.md
        """
        ---
        name: kent
        description: Fixture.
        ---
        """
      * > eli --pattern idol kent
        """
        """

    Scenario: a hit in the home agent shows its home path
      * > touch ~/dude/silos/kent/.claude/agents/kent.md
        """
        ---
        name: kent
        ---
        """
      * > eli --pattern idol kent
        """
        ~/dude/silos/kent/.claude/agents/kent.md:1 description missing
        """

    Scenario: a missing agent is reported with its home path
      * > eli --pattern idol kent
        """
        kent idol/agent has no file ~/dude/silos/kent/.claude/agents/kent.md
        """

    Scenario: a missing CLAUDE.md is reported
      * > touch mars/notes.md
        """
        # Mars
        """
      * > eli --pattern idol mars
        """
        mars idol/claude has no file CLAUDE.md
        mars idol/agent has no file ~/dude/silos/mars/.claude/agents/mars.md
        """

    Scenario: a missing folder is a usage error
      * > eli --pattern idol mars 2>&1 | paste -s - | grep -x "usage: mars is not a folder"
        """
        usage: mars is not a folder
        """

    Scenario: a home that does not exist has no home files
      * > HOME=~/none eli --pattern idol kent 2>&1 | paste -s - | grep -x "kent idol/agent has no file ~/dude/silos/kent/.claude/agents/kent.md"
        """
        kent idol/agent has no file ~/dude/silos/kent/.claude/agents/kent.md
        """

    Scenario: an empty home has no home files
      * > touch .eli.yml
        """
        patterns:
          idol:
            claude: CLAUDE.md
            agent: "~$HOME/agents/{name}.md"
        """
      * > touch ~/agents/kent.md
        """
        ---
        name: kent
        ---
        """
      * > HOME= eli --pattern idol kent 2>&1 | paste -s - | grep -x "kent idol/agent has no file ~$(cd ../.. && pwd -P)/agents/kent.md"
        """
        kent idol/agent has no file ~$HOME/agents/kent.md
        """

    Scenario: a config idol overrides the home path
      * > touch .eli.yml
        """
        patterns:
          idol:
            claude: CLAUDE.md
            agent: ~/agents/{name}.md
        """
      * > eli --pattern idol kent
        """
        kent idol/agent has no file ~/agents/kent.md
        """

  Rule: a silo base is an idol of its own

    Scenario: the silo base is checked as an idol
      * > touch ~/dude/silos/kent/CLAUDE.md
        """
        # Kent
        """
      * > touch ~/dude/silos/kent/.claude/agents/kent.md
        """
        ---
        name: kent
        description: Fixture.
        ---
        """
      * > eli --pattern idol ~/dude/silos/kent
        """
        """
