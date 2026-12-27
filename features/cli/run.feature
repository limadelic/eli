Feature: Run

  Rule: a folder named like an md file is skipped

    @local:agentdir
    Scenario: a folder named like an md file in an agents folder is skipped
      * > eli agents
        """
        """

  Rule: a SKILL.md in an agents folder does not check skills

    @local:agentneedy
    Scenario: a SKILL.md in an agents folder with a missing skill is silent
      * > cd .claude/agents
      * > eli SKILL.md
        """
        """

  Rule: a null byte in a link target is shown as \0

    Scenario: a null byte in a link target is shown as \0
      * > printf -- '- [a](a\0b.md)\n' > CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 link a\0b.md does not exist
        """
