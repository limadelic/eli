Feature: Pattern with real files

  Rule: an idol with its files gives no lines

    @local:pattern/real/idolfull
    Scenario: an idol with its CLAUDE.md and agent gives no lines
      * > eli idol mars

    @local:pattern/real/idolagent
    Scenario: an idol with only its agent is missing its CLAUDE.md
      * > eli idol mars
        """
        mars idol/claude has no file CLAUDE.md
        """

    @local:pattern/real/idolclaude
    Scenario: an idol with only its CLAUDE.md is missing its agent
      * > eli idol mars
        """
        mars idol/agent has no file .claude/agents/mars.md
        """

  Rule: a solo with its files gives no lines

    @local:pattern/real/solofull
    Scenario: a solo with clean files gives no lines
      * > eli solo moon

  Rule: a fork local with a date is cut through the fork word

    @local:pattern/real/forkdate
    Scenario: a fork local with a date gives the nodate line
      * > eli fork moon
        """
        moon/CLAUDE.local.nova.md:5 local/nodate has a date, cut it
        """
