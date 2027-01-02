Feature: Solo

  Solo checks the files of a solo folder, each by its rules, and names each folder it cannot use. A solo with clean files gives no lines.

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

  Rule: a present file of a solo is linted by its rules

    @local:solohit
    Scenario: a finding comes after the missing files
      * > cat moon/CLAUDE.md
        """
        # Moon
        """
      * > cat moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        ---
        """
      * > eli solo moon
        """
        moon solo/agent has no file .claude/agents/moon.md
        moon/.claude/skills/moon/SKILL.md:1 description missing
        """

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

  Rule: a solo names each folder it cannot use

    Scenario: a solo with no folder names the usage
      * > eli solo
        """
        usage: solo needs a folder
        """

    @local:moon
    Scenario: a missing folder and a file are named and a real folder is not
      * > eli solo nope moon notes.md
        """
        usage: nope is not a folder
        usage: notes.md is not a folder
        """

    Scenario: the root folder is named as not named
      * > eli solo /
        """
        usage: solo needs a named folder
        """
