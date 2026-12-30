Feature: Walks

  Rule: a folder given with ./ keeps ./ before its paths

    @local:local/walks/lanes
    Scenario: the findings of ./fork show the path with ./fork/ before it
      * > eli local ./fork
        """
        ./fork/CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """

  Rule: a folder given with a slash has one slash in its paths

    @local:local/walks/lanes
    Scenario: the findings of moon/ show one slash in the path
      * > eli local moon/
        """
        moon/CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """

  Rule: a file with .bak after the local name is not read

    @local:local/walks/shelf
    Scenario: a .bak local is not read and a local beside it is
      * > eli local .
        """
        CLAUDE.local.md:7 local/nohuman names the human, cut the name
        """

  Rule: a fork local in a folder is read

    @local:local/walks/pocket
    Scenario: a folder with only a fork local gives its findings
      * > eli local .
        """
        CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """
