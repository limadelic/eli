Feature: Pattern config

  Rule: patterns merge per name, the nearest config wins

    Background:
      * > touch ~/.eli.yml
        """
        patterns:
          duo:
            claude: CLAUDE.md
            skill: .claude/skills/{name}/SKILL.md
        """
      * > touch .eli.yml
        """
        patterns:
          trio:
            claude: CLAUDE.md
        """
      * > touch moon/CLAUDE.md
        """
        # Moon
        """

    Scenario: a home pattern works next to a project pattern
      * > eli --pattern duo moon
        """
        moon duo/skill has no file .claude/skills/moon/SKILL.md
        """

    Scenario Outline: a pattern hint lists all names in order
      * > eli <args>
        """
        <line>
        """

      Examples:
        | args                | line                                                |
        | --pattern           | usage: --pattern needs a value, use duo, fork, idol, solo, trio |
        | --pattern nope moon | usage: unknown pattern "nope", use duo, fork, idol, solo, trio  |

    Scenario: the nearest pattern wins
      * > touch .eli.yml
        """
        patterns:
          duo:
            claude: NOTES.md
        """
      * > eli --pattern duo moon
        """
        moon duo/claude has no file NOTES.md
        """

    Scenario: the nearest pattern hides the home one
      * > touch .eli.yml
        """
        patterns:
          duo:
            claude: NOTES.md
        """
      * > eli --pattern duo moon 2>&1 | wc -l
        """
        1
        """

  Rule: a bad pattern entry is reported

    Scenario Outline: a bad pattern entry is reported
      * > touch .eli.yml
        """
        <config>
        """
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > eli --pattern solo moon
        """
        <line>
        """

      Examples:
        | config                              | line                                                                |
        | patterns: duo                       | .eli.yml patterns: is not a map                                     |
        | patterns:\n  duo:                   | .eli.yml patterns: duo is not a map                                 |
        | patterns:\n  duo:\n    x: CLAUDE.md | .eli.yml patterns: duo unknown kind "x", use agent, claude, local or skill |
        | patterns:\n  duo:\n    claude: 3    | .eli.yml patterns: duo.claude is not a path                         |
        | patterns:\n  duo:\n    claude: ""   | .eli.yml patterns: duo.claude is not a path                         |
        | patterns:\n  fork:\n    local: x.{name}.{name}.md | .eli.yml patterns: fork.local must have {name} one time |
        | patterns:\n  fork:\n    local: notes.md | .eli.yml patterns: fork.local must have {name} one time |
        | patterns:\n  rules:\n    claude: CLAUDE.md | .eli.yml patterns: rules is a command word |
        | patterns:\n  skill:\n    claude: CLAUDE.md | .eli.yml patterns: skill is a command word |
        | patterns:\n  local:\n    claude: CLAUDE.md | .eli.yml patterns: local is a command word |

    Scenario: a bad pattern entry is not in the hint
      * > touch .eli.yml
        """
        patterns:
          x: 5
        """
      * > eli --pattern bogus . 2>&1 | grep "use fork, idol, solo$"
        """
        usage: unknown pattern "bogus", use fork, idol, solo
        """

    Scenario: a named bad pattern shows its fault
      * > touch .eli.yml
        """
        patterns:
          x: 5
        """
      * > eli --pattern x . 2>&1
        """
        .eli.yml patterns: x is not a map
        """
