Feature: Output

  Rule: findings come out in line order

    @local:local/lines/mixed
    Scenario: findings from several rules come out in line order
      * > cat CLAUDE.local.md
        """
        ## Rules
        - moon: the human asked
        - saturn: shipped 2026-12-08
        - main lane here
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:2 local/nohuman names the human, cut the name
        CLAUDE.local.md:3 local/nodate has a date, cut it
        CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

  Rule: the path prints as typed

    @local:cli/notesdir
    Scenario: a relative path prints as typed
      * > cat notes/CLAUDE.local.md
        """
        ## Locals

        - moon pluto $HOME/.claude/skills/pluto.md
        """
      * > cd notes
      * > eli ./CLAUDE.local.md
        """
        ./CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """
