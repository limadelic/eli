Feature: Output

  Rule: local/keyed

    Scenario: hits from several rules come out in line order
      * > touch CLAUDE.local.md
        """
        ## Rules
        - moon: the human asked
        - saturn: shipped 2026-12-08
        - main lane here
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:2 local/nohuman names the human
        CLAUDE.local.md:3 local/nodate has a date
        CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

  Rule: printed path is the path as given

    Scenario: an absolute path prints absolute
      * > touch CLAUDE.local.md
        """
        ## Locals

        - moon pluto $HOME/.claude/skills/pluto.md
        """
      * > eli $HOME/.claude/skills/CLAUDE.local.md
        """
        /.claude/skills/CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

    Scenario: a relative path prints as typed
      * > touch notes/CLAUDE.local.md
        """
        ## Locals

        - moon pluto $HOME/.claude/skills/pluto.md
        """
      * > cd notes
      * > eli ./CLAUDE.local.md
        """
        ./CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

    Scenario: a file under a directory prints the directory as typed
      * > touch .eli.yml
        """
        """
      * > touch agents/x.md
        """
        ---
        description: Fixture.
        ---
        """
      * > eli ./agents
        """
        ./agents/x.md:1 name missing
        """

    Scenario: a directory typed with a trailing slash prints one slash
      * > touch .eli.yml
        """
        """
      * > touch agents/x.md
        """
        ---
        description: Fixture.
        ---
        """
      * > eli agents/
        """
        agents/x.md:1 name missing
        """

  Rule: a usage line goes to stderr

    Scenario Outline: a usage line is not on stdout
      * > eli <args> 2>/dev/null
        """
        """

      Examples:
        | args               |
        | -x CLAUDE.local.md |
        | local -x           |

    Scenario Outline: a config line is not on stdout
      * > touch .eli.yml
        """
        <config>
        """
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli CLAUDE.local.md 2>/dev/null
        """
        """

      Examples:
        | config        |
        | width: [      |
        | sections: off |
        | width: 80     |

    Scenario: a hit stays on stdout
      * > touch CLAUDE.local.md
        """
        ## Rules

        * moon: main lane
        """
      * > eli CLAUDE.local.md 2>/dev/null
        """
        CLAUDE.local.md:3 bullet * > -
        """
