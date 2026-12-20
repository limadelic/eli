Feature: Solo

  Background:
    * > touch .eli.yml
      """
      patterns:
        solo:
          claude: CLAUDE.md
          skill: .claude/skills/{name}/SKILL.md
          agent: .claude/agents/{name}.md
      """

  Rule: a solo has a CLAUDE.md, a skill and an agent of its name

    Scenario: a solo with all its files is clean
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > touch moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > touch moon/.claude/agents/moon.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > eli --pattern solo moon
        """
        """

    Scenario: each missing file of a solo is reported in pattern order
      * > touch moon/.claude/agents/moon.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > eli --pattern solo moon/
        """
        moon/ solo/claude has no file CLAUDE.md
        moon/ solo/skill has no file .claude/skills/moon/SKILL.md
        """

    Scenario: a dot folder takes its name from the real folder
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > cd moon
      * > eli --pattern solo .
        """
        . solo/skill has no file .claude/skills/moon/SKILL.md
        . solo/agent has no file .claude/agents/moon.md
        """

    Scenario: a folder name keeps its dollar signs
      * > touch my$$app/CLAUDE.md
        """
        # Moon
        """
      * > eli --pattern solo 'my$$app'
        """
        my$$app solo/skill has no file .claude/skills/my$$app/SKILL.md
        my$$app solo/agent has no file .claude/agents/my$$app.md
        """

  Rule: a present file of a solo is linted by its kind

    Scenario: a hit comes after the missing files
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > touch moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        ---
        """
      * > eli --pattern solo moon
        """
        moon solo/agent has no file .claude/agents/moon.md
        moon/.claude/skills/moon/SKILL.md:1 description missing
        """

    Scenario: an unreadable file is reported on stderr
      * > touch moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > touch moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > chmod 000 moon/.claude/skills/moon/SKILL.md
      * > eli --pattern solo moon 2>&1 >/dev/null
        """
        moon/.claude/skills/moon/SKILL.md cannot be read
        """

    Scenario: the other files run past an unreadable file
      * > touch moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > touch moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > chmod 000 moon/.claude/skills/moon/SKILL.md
      * > eli --pattern solo moon 2>/dev/null
        """
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * > -
        """

    Scenario Outline: a folder that cannot be read is reported once, with no missing files
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > touch moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > touch moon/.claude/agents/moon.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > chmod <mode> moon/.claude
      * > eli --pattern solo moon 2>&1 | paste -s - | grep -x "moon/.claude cannot be read"
        """
        moon/.claude cannot be read
        """

      Examples:
        | mode |
        | 644  |
        | 000  |

    Scenario: a folder that can be entered but not listed is checked
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > touch moon/.claude/skills/moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > chmod 311 moon/.claude
      * > eli --pattern solo moon 2>&1 | paste -s - | grep -x "moon solo/agent has no file .claude/agents/moon.md"
        """
        moon solo/agent has no file .claude/agents/moon.md
        """

    Scenario: a hit keeps the folder as typed
      * > touch moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > eli --pattern solo ./moon
        """
        ./moon solo/skill has no file .claude/skills/moon/SKILL.md
        ./moon solo/agent has no file .claude/agents/moon.md
        ./moon/CLAUDE.md:3 bullet * > -
        """

  Rule: a wrong pattern call is a usage error

    Scenario Outline: a wrong pattern call is refused
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > eli <args>
        """
        <line>
        """

      Examples:
        | args                                | line                                           |
        | --pattern                           | usage: --pattern needs a value, use fork, idol, solo       |
        | --pattern nope moon                 | usage: unknown pattern "nope", use fork, idol, solo        |
        | --pattern solo moon/CLAUDE.md       | usage: moon/CLAUDE.md is not a folder          |
        | --pattern solo --profile local moon | usage: --pattern cannot be used with --profile |
        | --pattern solo --rules local        | usage: --pattern cannot be used with --rules   |
        | --pattern solo /                    | usage: --pattern needs a named folder          |
        | --pattern solo mars                 | usage: mars is not a folder                    |

    Scenario: a folder argument does not expand to the home
      * > touch ~/notes/CLAUDE.md
        """
        # Notes
        """
      * > eli --pattern solo "~/notes" 2>&1 | paste -s - | grep -x "usage: ~/notes is not a folder"
        """
        usage: ~/notes is not a folder
        """

  Rule: a config fault in a pattern run is the same as in a plain run

    Scenario: a broken config is reported
      * > touch .eli.yml
        """
        width: [
        """
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > eli --pattern solo moon
        """
        .eli.yml does not parse
        """

    Scenario: a broken config gives no pattern lines
      * > touch .eli.yml
        """
        width: [
        """
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > eli --pattern solo moon 2>/dev/null
        """
        """

    Scenario Outline: an unknown rule keeps the hits
      * > touch .eli.yml
        """
        bogus: 1
        """
      * > touch moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > eli <args> 2>/dev/null
        """
        moon/CLAUDE.md:3 bullet * > -
        """

      Examples:
        | args                |
        | moon/CLAUDE.md      |
        | --pattern solo moon |

    Scenario Outline: an unknown rule is reported on stderr
      * > touch .eli.yml
        """
        bogus: 1
        """
      * > touch moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > eli <args> 2>&1 >/dev/null
        """
        .eli.yml unknown rule bogus
        """

      Examples:
        | args                |
        | moon/CLAUDE.md      |
        | --pattern solo moon |
