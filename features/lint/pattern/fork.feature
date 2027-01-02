Feature: Fork

  A fork is a second local of an agent, such as CLAUDE.local.nova.md, with a row in the ## Locals of the first. Fork reports a row with no file, and a file with no row.

  Rule: each fork in the locals index has its own local

    @local:forkmissing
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

    @local:forkpath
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

    @local:forknorow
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

    @local:vega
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

  Rule: a local in another word's slot takes its rules from its name

    @local:duoslot
    Scenario: a fork named local in another word's slot gets the fork rules
      * > ls moon
        """
        CLAUDE.local.moon.md
        """
      * > eli duo moon
        """
        moon/CLAUDE.local.moon.md:1 local/shape a fork has no "## Riley"
        """

    @local:duocore
    Scenario: a core named local in another word's slot gets the core rules
      * > cat moon/L-moon.md
        """
        # moon

        ## Rules
        - moon: Fixture.
        """
      * > eli duo moon

  Rule: a fork local with a date is cut through the fork word

    @local:forkdate
    Scenario: a fork local with a date gives the nodate line
      * > cat moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "a"

        ## Rules
        - nova: shipped 2026-12-08
        """
      * > eli fork moon
        """
        moon/CLAUDE.local.nova.md:5 local/nodate has a date, cut it
        """

  Rule: a local in the fork slot is a fork whatever its name

    @local:forkcfg
    Scenario: a fork local from the config gets the fork rules
      * > ls moon
        """
        CLAUDE.local.md
        L-nova.md
        """
      * > eli fork moon
        """
        moon/L-nova.md:1 local/shape a fork has no "## Riley"
        moon/L-nova.md:3 local/shape "## Locals" is not for a fork, see eli rules local
        """

    @local:forkslot
    Scenario: a fork slot file with no fork name gets the fork rules
      * > ls moon
        """
        CLAUDE.local.md
        nova.md
        """
      * > eli fork moon
        """
        moon/nova.md:1 local/shape a fork has no "## Riley"
        """
