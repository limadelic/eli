@todo
Feature: Fork

  Rule: each fork in the locals index has its own local

    Background:
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        - sol: $HOME/.claude/skills/moon/CLAUDE.local.sol.md

        ## Rules
        - moon: Fixture.
        """

    Scenario: a fork with its local is clean
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > touch moon/CLAUDE.local.sol.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - sol: Fixture.
        """
      * > eli fork moon
        """
        """

    Scenario: each missing fork local is reported in row order
      * > eli fork moon
        """
        moon fork/local has no file CLAUDE.local.nova.md
        moon fork/local has no file CLAUDE.local.sol.md
        """

    Scenario: a fork local is linted by the local rules
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: shipped 2026-12-08
        """
      * > touch moon/CLAUDE.local.sol.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - sol: Fixture.
        """
      * > eli fork moon
        """
        moon/CLAUDE.local.nova.md:5 local/nodate has a date
        """

    Scenario: a fork local with todo first is linted by the fork rules
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Todo
        - nova: Fixture.

        ## Riley
        - "Fixture."
        """
      * > touch moon/CLAUDE.local.sol.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - sol: Fixture.
        """
      * > eli fork moon
        """
        moon/CLAUDE.local.nova.md:4 local/shape "## Riley" must be the first section of a fork
        """

  Rule: a fork row points to the fork local

    Scenario: a wrong fork path is reported
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: /moon/nova.md
        """
      * > touch moon/CLAUDE.local.nova.md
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

    Scenario: a relative fork path is reported
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: moon/CLAUDE.local.nova.md
        """
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon fork/local nova is moon/CLAUDE.local.nova.md, not $(pwd -P)/moon/CLAUDE.local.nova.md"
        """
        moon fork/local nova is moon/CLAUDE.local.nova.md, not $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        """

    Scenario: a fork named twice is reported once
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        """
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon fork/local has no file CLAUDE.local.nova.md"
        """
        moon fork/local has no file CLAUDE.local.nova.md
        """

    Scenario: a fork path through a linked folder is right
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/mond/CLAUDE.local.nova.md
        """
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > ln -s moon mond
      * > eli fork moon
        """
        """

  Rule: a config can name the fork local

    Scenario: a config fork local is checked
      * > touch .eli.yml
        """
        patterns:
          fork:
            local: "L-{name}.md"
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/L-nova.md
        """
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon fork/local has no file L-nova.md"
        """
        moon fork/local has no file L-nova.md
        """

    Scenario: a config fork local is linted by the fork rules
      * > touch .eli.yml
        """
        patterns:
          fork:
            local: "L-{name}.md"
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/L-nova.md
        """
      * > touch moon/L-nova.md
        """
        # nova

        ## Locals
        - nova: $HOME/.claude/skills/moon/L-nova.md
        """
      * > eli fork moon
        """
        moon/L-nova.md:1 local/shape a fork has no "## Riley"
        moon/L-nova.md:3 local/shape "## Locals" is not for a fork, use "## Riley", "## Todo" or "## Rules"
        """
      * > eli fork moon 2>&1 | wc -l
        """
        2
        """

    Scenario: a home fork local is checked in the home
      * > touch .eli.yml
        """
        patterns:
          fork:
            local: "~/L-{name}.md"
        """
      * > touch ~/L-nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/L-nova.md
        """
      * > eli fork moon
        """
        """

    Scenario: a wrong row to a home fork local shows the full path
      * > touch .eli.yml
        """
        patterns:
          fork:
            local: "~/L-{name}.md"
        """
      * > touch ~/L-nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: /moon/nova.md
        """
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon fork/local nova is /moon/nova.md, not $(cd && pwd -P)/L-nova.md"
        """
        moon fork/local nova is /moon/nova.md, not $HOME/L-nova.md
        """

    Scenario: a home row is shown as written
      * > touch .eli.yml
        """
        patterns:
          fork:
            local: "~/L-{name}.md"
        """
      * > touch ~/L-nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: ~/L-nova.md
        """
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon fork/local nova is ~/L-nova.md, not $(cd && pwd -P)/L-nova.md"
        """
        moon fork/local nova is ~/L-nova.md, not $HOME/L-nova.md
        """

  Rule: each fork local has a row

    Scenario: a fork local with no row is reported
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        """
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > touch moon/CLAUDE.local.sol.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - sol: Fixture.
        """
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon fork/local CLAUDE.local.sol.md has no row"
        """
        moon fork/local CLAUDE.local.sol.md has no row
        """

    Scenario: a fork local with no locals index is reported
      * > touch mars/CLAUDE.local.sol.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - sol: Fixture.
        """
      * > eli fork mars 2>&1 | paste -s - | grep -x "mars fork/local CLAUDE.local.sol.md has no row"
        """
        mars fork/local CLAUDE.local.sol.md has no row
        """

    Scenario: a fork folder that cannot be listed is reported
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/CLAUDE.local.nova.md
        """
      * > touch moon/CLAUDE.local.nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > chmod 311 moon
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon cannot be read"
        """
        moon cannot be read
        """

    @todo
    Scenario: a fork run with an unreadable local
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - sol: $HOME/.claude/skills/moon/CLAUDE.local.sol.md
        """
      * > chmod 000 moon/CLAUDE.local.md
      * > eli fork moon
        """
        moon/CLAUDE.local.md cannot be read
        """

    Scenario: a config fork local with no row is reported
      * > touch .eli.yml
        """
        patterns:
          fork:
            local: "L-{name}.md"
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/L-nova.md
        """
      * > touch moon/L-nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > touch moon/L-sol.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - sol: Fixture.
        """
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon fork/local L-sol.md has no row"
        """
        moon fork/local L-sol.md has no row
        """

    Scenario: a fork slot file is a fork, whatever its name
      * > touch .eli.yml
        """
        patterns:
          fork:
            claude: CLAUDE.md
            local: "{name}.md"
        """
      * > touch moon/CLAUDE.md
        """
        # Moon
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/nova.md
        """
      * > touch moon/nova.md
        """
        ## Rules
        - nova: Fixture.
        """
      * > eli fork moon 2>&1
        """
        moon/nova.md:1 local/shape a fork has no "## Riley"
        """

    Scenario: a config local slot named like a fork is a fork
      * > touch .eli.yml
        """
        patterns:
          duo:
            local: "CLAUDE.local.{name}.md"
        """
      * > touch moon/CLAUDE.local.moon.md
        """
        # moon

        ## Rules
        - moon: Fixture.
        """
      * > eli duo moon
        """
        moon/CLAUDE.local.moon.md:1 local/shape a fork has no "## Riley"
        """

    Scenario: a config local slot named like a core is a core
      * > touch .eli.yml
        """
        patterns:
          duo:
            local: "L-{name}.md"
        """
      * > touch moon/L-moon.md
        """
        # moon

        ## Rules
        - moon: Fixture.
        """
      * > eli duo moon
        """
        """

    Scenario: a folder is not a fork local
      * > touch moon/CLAUDE.local.sol.md/notes.md
        """
        # Sol
        """
      * > eli fork moon 2>&1
        """
        """

    Scenario: a fork template folder that cannot be read is reported
      * > touch .eli.yml
        """
        patterns:
          fork:
            local: "locals/{name}.md"
        """
      * > touch moon/CLAUDE.local.md
        """
        ## Locals
        - nova: $HOME/.claude/skills/moon/locals/nova.md
        - sol: $HOME/.claude/skills/moon/locals/sol.md
        """
      * > touch moon/locals/nova.md
        """
        ## Riley
        - "Fixture."

        ## Rules
        - nova: Fixture.
        """
      * > chmod 000 moon/locals
      * > eli fork moon 2>&1 | paste -s - | grep -x "moon/locals cannot be read"
        """
        moon/locals cannot be read
        """

  Rule: a folder with no forks gives nothing

    Scenario: a folder with no local is clean
      * > touch mars/CLAUDE.md
        """
        # Mars
        """
      * > eli fork mars
        """
        """

    Scenario: a local with no locals index is clean
      * > touch mars/CLAUDE.local.md
        """
        ## Rules
        - mars: Fixture.
        """
      * > eli fork mars
        """
        """
