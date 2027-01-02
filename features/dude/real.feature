Feature: Pattern with real files

  Rule: an idol with its files gives no lines

    @local:idolfull
    Scenario: an idol with its CLAUDE.md and agent gives no lines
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
      * > eli idol mars
        """
        mars idol/claude has no file CLAUDE.md
        """

    @local:idolclaude
    Scenario: an idol with only its CLAUDE.md is missing its agent
      * > eli idol mars
        """
        mars idol/agent has no file .claude/agents/mars.md
        """

  Rule: a solo with its files gives no lines

    @local:solofull
    Scenario: a solo with clean files gives no lines
      * > ls moon
        """
        CLAUDE.md
        """
      * > ls moon/.claude/agents
        """
        moon.md
        """
      * > ls moon/.claude/skills/moon
        """
        SKILL.md
        """
      * > cat moon/CLAUDE.md
        """
        - See [moon](.claude/skills/moon/SKILL.md).
        """
      * > eli solo moon

  Rule: a fork local with a date is cut through the fork word

    @local:forkdate
    Scenario: a fork local with a date gives the nodate line
      * > cat moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "a"

        ## Rules
        - nova: shipped 2026-12-08
        """
      * > eli fork moon
        """
        moon/CLAUDE.local.nova.md:5 local/nodate has a date, cut it
        """
