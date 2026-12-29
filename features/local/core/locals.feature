Feature: Locals

  Rule: a Locals row is a fork name and a path

    @local:local/lines/badlocals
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
        $HOME/.claude/skills/CLAUDE.local.md:3 local/index must be the full path of an .md file
        $HOME/.claude/skills/CLAUDE.local.md:4 local/index row must be "- <fork name>: <abs path>"
        """
