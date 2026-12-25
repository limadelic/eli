Feature: Local

  Rule: eli skill and eli local check paths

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
      * > eli local short/SKILL.md
        """
        short/SKILL.md:6 local/keyed must be "- <key>: <words>"
        """

    Scenario: a named file with the local profile hits
      * > touch notes.md
        """
        ## Rules

        - main lane here
        """
      * > eli local notes.md
        """
        notes.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a named local with hits
      * > touch notes.md
        """
        Fixture.

        - main lane here
        """
      * > eli local notes.md
        """
        notes.md:3 local/keyed must be "- <key>: <words>"
        notes.md:3 local/shape row is under no section, use "## Locals", "## Riley", "## Todo" or "## Rules"
        """

    Scenario: a fork file with the local profile is judged as a fork
      * > touch CLAUDE.local.nova.md
        """
        ## Rules
        - cukes: write it
        ## Locals
        """
      * > eli local CLAUDE.local.nova.md
        """
        CLAUDE.local.nova.md:1 local/shape a fork has no "## Riley"
        CLAUDE.local.nova.md:3 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: a fork file with an accent in its name is read under the C locale
      * > touch CLAUDE.local.café.md
        """
        ## Rules
        - cukes: write it
        ## Locals
        """
      * > LC_ALL=C eli local CLAUDE.local.café.md
        """
        CLAUDE.local.café.md:1 local/shape a fork has no "## Riley"
        CLAUDE.local.café.md:3 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"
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
