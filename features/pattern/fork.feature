Feature: Fork

  Rule: each fork in the locals index has its own local

    @local:pattern/fork/forkmissing
    Scenario: each missing fork local is reported in row order
      * > cat moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        - sol: $HOME/.claude/skills/moon/CLAUDE.local.sol.md

        ## Rules
        - moon: Fixture.
        """
      * > eli fork moon
        """
        moon fork/local has no file CLAUDE.local.nova.md
        moon fork/local has no file CLAUDE.local.sol.md
        """

  Rule: a fork row points to the fork local

    @local:pattern/fork/forkpath
    Scenario: a wrong fork path is reported
      * > cat moon/CLAUDE.local.md
        """
        ## Locals
        - nova: /moon/nova.md
        """
      * > cat moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > eli fork moon
        """
        moon fork/local nova is /moon/nova.md, not $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        """

  Rule: each fork local has a row

    @local:pattern/fork/forknorow
    Scenario: a fork local with no row is reported
      * > cat moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        """
      * > cat moon/CLAUDE.local.sol.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - sol: Fixture.
        """
      * > eli fork moon
        """
        moon fork/local CLAUDE.local.sol.md has no row
        """

  Rule: the config gives the files of a fork

    @local:pattern/fork/vega
    Scenario: the config gives the files of a fork
      * > cat .eli.yml
        """
        patterns:
          fork:
            local: locals/{name}
            claude: CLAUDE.md
        """
      * > cat moon/CLAUDE.local.md
        """
        ## Locals
        - mars: $HOME/.claude/skills/moon/locals/mars

        ## Rules
        - moon: Fixture.
        """
      * > eli fork moon
        """
        moon fork/local sol has no row
        moon fork/local has no file locals/mars
        moon fork/claude has no file CLAUDE.md
        """

  Rule: a local in the fork slot is a fork whatever its name

    @local:pattern/fork/forkcfg
    Scenario: a fork local from the config gets the fork rules
      * > eli fork moon
        """
        moon/L-nova.md:1 local/shape a fork has no "## Riley"
        moon/L-nova.md:3 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"
        """

    @local:pattern/fork/forkslot
    Scenario: a fork slot file with no fork name gets the fork rules
      * > eli fork moon
        """
        moon/nova.md:1 local/shape a fork has no "## Riley"
        """
