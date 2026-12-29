Feature: Shape

  Rule: a local has Riley, Todo and Rules, in that order

    @local:local/core/shape/badsections
    Scenario: an unknown section and a section out of order are reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: say the result first

        ## Lanes

        - saturn: the ls branch

        ## Riley

        - "Get eli local done."
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:5 local/shape "## Lanes" is not a section, use "## Locals", "## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"
        $HOME/.claude/skills/CLAUDE.local.md:9 local/shape "## Riley" must be before "## Rules"
        """

    @local:local/core/shape/cards
    Scenario: plans and cards are sections, an unknown one is reported
      * > cat CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Plans

        - moon: what it is, ~/plans/moon.md

        ## Cards

        - 7: what it is

        ## Zebra

        - sol: moon
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:13 local/shape "## Zebra" is not a section, use "## Locals", "## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"
        """

    @local:local/core/shape/crlf
    Scenario: a local with Windows line ends is checked
      * > cat CLAUDE.local.md
        """
        ## Rules

        - kld: say it clean

        ## Riley

        - "Get eli local done."
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:5 local/shape "## Riley" must be before "## Rules"
        """
