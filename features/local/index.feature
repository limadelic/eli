Feature: Local index

  The index is the list of forks under ## Locals, each with its name and its full path. A bad row, or too many of them, is reported.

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
        $HOME/.claude/skills/CLAUDE.local.md:3 local/index must be a full .md path, from / and not ~
        $HOME/.claude/skills/CLAUDE.local.md:4 local/index row must be "- <fork name>: <abs path>"
        """

  Rule: Locals: limit 10 rows of 200 characters, or less in .eli.yml

    @local:manylocals
    Scenario: more than 10 locals is reported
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

    @local:longlocal
    Scenario: with no local key a Locals row over 200 characters is reported
      * > grep -c '.\{201\}' CLAUDE.local.md
        """
        1
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 200 characters, cut 1
        """

    @local:tenshort
    Scenario: 10 locals with a row at the limit is not reported
      * > cat .eli.yml
        """
        local:
          Locals:
            chars: 40
        """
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
        - mars10: /moon/abcdefghijabcdefghija.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md is clean
        """

    @local:longshort
    Scenario: a locals row over the limit is reported
      * > cat .eli.yml
        """
        local:
          Locals:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Locals

        - mars: /moon/abcdefghijabcdefghijabcdefghija.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/linelen over 40 characters, cut 6
        """

    @local:otherlimit
    Scenario: a lower limit of Rules does not touch Locals
      * > cat .eli.yml
        """
        local:
          Rules:
            chars: 40
        """
      * > cat CLAUDE.local.md
        """
        ## Locals

        - mars: /moon/abcdefghijabcdefghijabcdefghija.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md is clean
        """

    @local:maxlocals
    Scenario: a Locals limit of five reports the sixth row
      * > cat .eli.yml
        """
        local:
          Locals:
            max: 5
        """
      * > cat CLAUDE.local.md
        """
        ## Locals

        - mars1: /moon/mars1.md
        - mars2: /moon/mars2.md
        - mars3: /moon/mars3.md
        - mars4: /moon/mars4.md
        - mars5: /moon/mars5.md
        - mars6: /moon/mars6.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:8 local/cap over 5 locals
        """

    @local:starpath
    Scenario: a star Locals row with a path that is not full is reported
      * > cat CLAUDE.local.md
        """
        ## Locals

        * fork: ~/x.md
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet * must be -
        $HOME/.claude/skills/CLAUDE.local.md:3 local/index must be a full .md path, from / and not ~
        """
