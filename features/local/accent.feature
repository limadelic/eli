Feature: Accent

  Rule: a local with an accent in its name is linted

    @local:local/accent
    Scenario: a local with an accent in its name is linted
      * > LC_ALL=C eli local CLAUDE.local.café.md
        """
        CLAUDE.local.café.md:1 local/shape a fork has no "## Riley"
        CLAUDE.local.café.md:5 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"
        """
