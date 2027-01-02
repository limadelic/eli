Feature: Local file

  A local is a CLAUDE.local.md, the file with the goal (Riley), the tasks (Todo) and the rules of one agent. File checks the one that you name, or the one in this folder.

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

  Rule: eli local checks the local of this folder

    @local:deep
    Scenario: the output has the path of the checked file
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        """
      * > cat deep/CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > cd deep
      * > eli local
        """
        $HOME/.claude/skills/deep/CLAUDE.local.md is clean
        """

  Rule: a folder given with ./ keeps ./ before its paths

    @local:lanes
    Scenario: the findings of ./fork show the path with ./fork/ before it
      * > ls fork
        """
        CLAUDE.local.mars.md
        """
      * > eli local ./fork
        """
        ./fork/CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """

  Rule: a file with .bak after the local name is not read

    @local:shelf
    Scenario: a .bak local is not read and a local beside it is
      * > ls
        """
        CLAUDE.local.mars.md.bak
        CLAUDE.local.md
        """
      * > eli local .
        """
        CLAUDE.local.md:7 local/nohuman names the human, cut the name
        """

  Rule: a fork local in a folder is read

    @local:pocket
    Scenario: a folder with only a fork local gives its findings
      * > ls
        """
        CLAUDE.local.mars.md
        """
      * > eli local .
        """
        CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """

  Rule: a local with an accent in its name is checked

    @local:accent
    Scenario: a local with an accent in its name is checked
      * > LC_ALL=C eli local CLAUDE.local.café.md
        """
        CLAUDE.local.café.md:1 local/shape a fork has no "## Riley"
        CLAUDE.local.café.md:5 local/shape "## Locals" is not for a fork, see eli rules local
        """

  Rule: a folder given with a slash has one slash in its paths

    @local:lanes
    Scenario: the findings of moon/ show one slash in the path
      * > ls moon
        """
        CLAUDE.local.mars.md
        """
      * > eli local moon/
        """
        moon/CLAUDE.local.mars.md:7 local/nohuman names the human, cut the name
        """

  Rule: a folder with no local is reported

    Scenario: a folder with no local is reported
      * > ls
      * > eli local
        """
        no file $HOME/.claude/skills/CLAUDE.local.md, check the path
        """

    Scenario: a named folder with no local is reported
      * > mkdir moon
      * > eli local moon
        """
        no file moon/CLAUDE.local.md, check the path
        """
