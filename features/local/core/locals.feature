Feature: Locals

  Rule: a Locals row is a fork name and a path

    @local:badlocals
    Scenario: a Locals row that is not a name and a path is reported
      * > cat CLAUDE.local.md
        """
        ## Locals

        - mars: skills/mars.md
        - moon pluto $HOME/.claude/skills/pluto.md
        - pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/index row is not a path
        $HOME/.claude/skills/CLAUDE.local.md:4 local/index row must be "- <fork name>: <abs path>"
        """
