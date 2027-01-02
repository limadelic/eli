Feature: Local sections

  Sections checks the order and the names of the sections of a local. Each section is used one time, and Locals is the first section of a core local.

  Rule: a local has Riley, Todo and Rules, in that order

    @local:badsections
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
        $HOME/.claude/skills/CLAUDE.local.md:5 local/shape "## Lanes" is not a section, see eli rules local
        $HOME/.claude/skills/CLAUDE.local.md:9 local/shape "## Riley" must be before "## Rules"
        """

    @local:cards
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
        $HOME/.claude/skills/CLAUDE.local.md:13 local/shape "## Zebra" is not a section, see eli rules local
        """

    @local:crlf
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

  Rule: each section is used one time

    @local:twice
    Scenario: a second riley and a second rules are reported
      * > cat CLAUDE.local.md
        """
        ## Riley
        - "Get eli local done."

        ## Rules
        - kld: say the result first

        ## Riley
        - "Again."

        ## Rules
        - moon: main lane
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:7 local/shape "## Riley" is already at line 1
        CLAUDE.local.md:10 local/shape "## Rules" is already at line 4
        """

  Rule: Locals is the first section of a core local

    @local:latelocals
    Scenario: Locals after another section is reported
      * > cat CLAUDE.local.md
        """
        ## Rules
        - kld: say the result first

        ## Locals
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/shape "## Locals" must be the first section
        """

    @local:h1locals
    Scenario: a Locals title of one hash is reported
      * > cat CLAUDE.local.md
        """
        # Locals
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape "# Locals" is not a section, use "## Locals"
        """
