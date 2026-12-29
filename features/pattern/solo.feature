Feature: Solo

  Rule: a present file of a solo is linted by its rules

    @local:pattern/real/solohit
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

  Rule: a solo names each folder it cannot use

    Scenario: a solo with no folder names the usage
      * > eli solo
        """
        usage: solo needs a folder
        """

    @local:cli/files/moon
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
