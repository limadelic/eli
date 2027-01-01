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
        $HOME/.claude/skills/CLAUDE.local.md:3 local/index must be the full path of an .md file
        $HOME/.claude/skills/CLAUDE.local.md:4 local/index row must be "- <fork name>: <abs path>"
        """

  Rule: a Locals section has at most 10 rows, and a row is at most 200 characters

    @local:manylocals
    Scenario: eleven locals is reported
      * > cat CLAUDE.local.md
        """
        ## Locals

        - mars1: /moon/mars1.md
        - mars2: /moon/mars2.md
        - mars3: /moon/mars3.md
        - mars4: /moon/mars4.md
        - mars5: /moon/mars5.md
        - mars6: /moon/mars6.md
        - mars7: /moon/mars7.md
        - mars8: /moon/mars8.md
        - mars9: /moon/mars9.md
        - mars10: /moon/mars10.md
        - mars11: /moon/mars11.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:13 local/cap over 10 locals
        """

    @local:tenlocals
    Scenario: ten locals with a path of 101 characters is not reported
      * > cat CLAUDE.local.md
        """
        ## Locals

        - mars1: /moon/mars1.md
        - mars2: /moon/mars2.md
        - mars3: /moon/mars3.md
        - mars4: /moon/mars4.md
        - mars5: /moon/mars5.md
        - mars6: /moon/mars6.md
        - mars7: /moon/mars7.md
        - mars8: /moon/mars8.md
        - mars9: /moon/mars9.md
        - mars10: /moon/abcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijab.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md is clean
        """

    @local:longlocal
    Scenario: a locals row over 200 characters is reported
      * > cat CLAUDE.local.md
        """
        ## Locals

        - mars: /moon/abcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefa.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 200 characters, cut 112
        """
