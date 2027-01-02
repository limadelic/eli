Feature: Local

  Local checks the file it is given, or the locals in a folder. Each finding shows the path as it was given.

  Rule: eli local checks the file it is given

    @local:notes
    Scenario: a named file is checked as a local
      * > cat notes.md
        """
        ## Rules

        - main lane here
        """
      * > eli local notes.md
        """
        notes.md:3 local/keyed must be "- <key>: <words>"
        """

  Rule: a folder given with ./ keeps ./ before its paths

    @local:lanes
    Scenario: the findings of ./fork show the path with ./fork/ before it
      * > eli local ./fork
        """
        ./fork/CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """

  Rule: a folder given with a slash has one slash in its paths

    @local:lanes
    Scenario: the findings of moon/ show one slash in the path
      * > eli local moon/
        """
        moon/CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """

  Rule: a file with .bak after the local name is not read

    @local:shelf
    Scenario: a .bak local is not read and a local beside it is
      * > eli local .
        """
        CLAUDE.local.md:7 local/nohuman names the human, cut the name
        """

  Rule: a fork local in a folder is read

    @local:pocket
    Scenario: a folder with only a fork local gives its findings
      * > eli local .
        """
        CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """
