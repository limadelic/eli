Feature: Pattern word

  Rule: a pattern name as the first word runs the pattern

    Background:
      * > touch .eli.yml
        """
        patterns:
          duo:
            claude: CLAUDE.md
            skill: .claude/skills/{name}/SKILL.md
          fix:
            claude: CLAUDE.md
            agent: .claude/agents/{name}.md
        """
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        """

    Scenario Outline: eli <pattern> is the same as --pattern <pattern>
      * > eli <pattern> moon > words.txt 2>&1; eli --pattern <pattern> moon 2>&1 | cmp words.txt - && echo same
        """
        same
        """

      Examples:
        | pattern |
        | solo    |
        | idol    |
        | fork    |
        | duo     |
        | fix     |

    Scenario: eli solo checks a folder
      * > eli solo moon
        """
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        """

    Scenario: a pattern word needs a folder
      * > eli solo
        """
        usage: solo needs a folder
        """

    Scenario: a path that looks like a pattern is linted
      * > touch fork/CLAUDE.local.md
        """
        ## Rules
        - moon: shipped 2026-12-08
        """
      * > eli ./fork
        """
        ./fork/CLAUDE.local.md:2 local/nodate has a date
        """

    Scenario: an unknown first word is a path with no hint
      * > eli bogus 2>&1 | paste -s - | grep -x "no file bogus"
        """
        no file bogus
        """
