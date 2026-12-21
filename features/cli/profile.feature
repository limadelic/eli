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
        CLAUDE.local.nova.md:3 local/shape "## Locals" is not a section, use "## Riley", "## Todo" or "## Rules"
        """
