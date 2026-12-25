@todo
Feature: Pattern word

  Rule: a pattern name as the first word runs the pattern

    @local:solomoon
    Scenario: eli solo checks a folder
      * > cat moon/CLAUDE.md
        """
        # Moon
        """
      * > eli solo moon
        """
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        """
