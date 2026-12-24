@gem
Feature: Dupkey

  Rule: what a local must pass

    Scenario: a key used two times is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        - moon: again
        """
      * > eli local
        """
        CLAUDE.local.md:4 local/dupkey repeats key moon
        """

  Rule: local/dupkey

    Scenario: a repeated two-word key hits at the second line
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit: no exit-code steps
        - error exit: again
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/dupkey repeats key error exit
        """

    Scenario: distinct two-word keys are clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit: a
        - error code: b
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: the same key in Todo and Rules is clean
      * > touch CLAUDE.local.md
        """
        ## Todo

        - cukes: write the shape of a local

        ## Rules

        - cukes: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a repeated key under Locals in a core hits at the second line
      * > touch CLAUDE.local.md
        """
        ## Locals

        - foo: $HOME/.claude/skills/foo.md
        - foo: $HOME/.claude/skills/bar.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/dupkey repeats key foo
        """

    Scenario: a repeated key under Locals in a fork hits at the second line
      * > touch CLAUDE.local.mars.md
        """
        ## Riley
        - "Get eli local done."

        ## Locals
        - foo: $HOME/.claude/skills/foo.md
        - foo: $HOME/.claude/skills/bar.md
        """
      * > eli CLAUDE.local.mars.md
        """
        CLAUDE.local.mars.md:6 local/dupkey repeats key foo
        """

    Scenario: a repeated key under no section hits
      * > touch CLAUDE.local.md
        """
        - kld: say the result first
        - kld: say it clean
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape row is under no section, use "## Locals", "## Riley", "## Todo" or "## Rules"
        CLAUDE.local.md:2 local/dupkey repeats key kld
        """
