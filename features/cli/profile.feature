Feature: Profile

  Rule: profile

    Scenario: a plain path with the local profile hits
      * > touch short/SKILL.md
        """
        ---
        name: short
        description: Fixture.
        ---
        ## Rules
        - no key
        """
      * > eli --profile local short/SKILL.md
        """
        short/SKILL.md:6 local/keyed must be "- <key>: <words>"
        """

    Scenario: a named file with the local profile hits
      * > touch notes.md
        """
        ## Rules

        - main lane here
        """
      * > eli --profile local notes.md
        """
        notes.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a fork file with the local profile is judged as a fork
      * > touch CLAUDE.local.nova.md
        """
        ## Rules
        - cukes: write it
        ## Locals
        """
      * > eli --profile local CLAUDE.local.nova.md
        """
        CLAUDE.local.nova.md:1 local/shape a fork has no "## Riley"
        CLAUDE.local.nova.md:3 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"
        """

  Rule: a profile name as the first word runs the profile

    Background:
      * > touch short/SKILL.md
        """
        ---
        name: short
        ---
        ## Rules
        - no key
        """

    Scenario Outline: eli <profile> is the same as --profile <profile>
      * > eli <profile> short/SKILL.md > words.txt 2>&1; eli --profile <profile> short/SKILL.md 2>&1 | cmp words.txt - && echo same
        """
        same
        """

      Examples:
        | profile |
        | skill   |
        | local   |

    Scenario: eli local checks a plain path
      * > eli local short/SKILL.md
        """
        short/SKILL.md:5 local/keyed must be "- <key>: <words>"
        """

    Scenario: eli local with no path checks the session local
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/nohuman names the human
        """

    Scenario: eli skill needs a path
      * > eli skill
        """
        usage: skill needs a path
        """

    Scenario: a folder named fork after local is a path
      * > touch fork/CLAUDE.local.md
        """
        ## Rules

        - main lane here
        """
      * > eli local ./fork
        """
        ./fork/CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """
