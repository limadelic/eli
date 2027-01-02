Feature: Global links

  Links checks that each relative link in the global CLAUDE.md is a file or a folder that exists.

  Rule: a relative link in the global CLAUDE.md must exist

    @global:linkfiles
    Scenario: links to real files, folders, paths and fenced code are silent
      * > cat ../CLAUDE.md
        """
        ---
        [a](moon.md)
        ---
        # Core rules
        # Pro
        - [anchor](moon.md#part)
        - [sub](sol/notes.md)
        - [folder](sol/)
        - [up](../)
        - [percent](my%20notes.md)
        ```
        [b](sol.md)
        ```
        """
      * > ls ..
        """
        CLAUDE.md
        moon.md
        my notes.md
        skills
        sol
        """
      * > eli global

    @global:globallink
    Scenario: a link to a missing file is reported
      * > cat ../CLAUDE.md
        """
        # Core rules
        # Pro
        - See [moon](moon.md).
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Pro link moon.md is not there
        """

    @global:linkmissing
    Scenario: links to missing files and folders give a finding on their line
      * > grep -n '](' ../CLAUDE.md
        """
        3:- [file](notes.md/)
        4:- [folder](sol/)
        5:- [query](moon.md?x=1)
        6:- [nul](a%00b.md)
        7:- ![image](moon.md)
        8:- [brackets](<my file.md>)
        12:[^1]: [b](moon.md)
        """

      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Pro link notes.md/ is not there
        ~/.claude/CLAUDE.md:4 Pro link sol/ is not there
        ~/.claude/CLAUDE.md:5 Pro link moon.md is not there
        ~/.claude/CLAUDE.md:6 Pro link a%00b.md is not there
        ~/.claude/CLAUDE.md:8 Pro link my file.md is not there
        ~/.claude/CLAUDE.md:12 Pro link moon.md is not there
        ~/.claude/CLAUDE.md:14 Pro link moon.md is not there
        """
