@todo
Feature: Idol

  Rule: an idol has a CLAUDE.md and an agent in the home silos

    @local:idolmars
    Scenario: an idol with no files is reported
      * > cat mars/notes.md
        """
        # Mars
        """
      * > eli idol mars
        """
        mars idol/claude has no file CLAUDE.md
        mars idol/agent has no file ~/dude/silos/mars/.claude/agents/mars.md
        """
