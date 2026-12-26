Feature: Dupkey

  Rule: a key is used one time in a section

    @local:rows/twomoons
    Scenario: a key used two times is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        - moon: again
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/dupkey repeats key moon, keep one
        """

    @local:rows/twofoos
    Scenario: a key used two times under Locals is reported
      * > cat CLAUDE.local.md
        """
        ## Locals

        - foo: $HOME/.claude/skills/foo.md
        - foo: $HOME/.claude/skills/bar.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/dupkey repeats key foo, keep one
        """

    @local:rows/nosection
    Scenario: a key used two times under no section is reported
      * > cat CLAUDE.local.md
        """
        - kld: say the result first
        - kld: say it clean
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape row is under no section, use "## Locals", "## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"
        CLAUDE.local.md:2 local/dupkey repeats key kld, keep one
        """
