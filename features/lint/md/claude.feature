Feature: Claude

  Claude checks a CLAUDE.md: it is read as an md, it has 200 lines at most, and a clean one is silent. A CLAUDE.md with one finding and no config gives only that line.

  Rule: a clean CLAUDE.md alone is silent

    @local:cleanmd
    Scenario: a clean CLAUDE.md alone is silent
      * > cat CLAUDE.md
        """
        - one
        """
      * > eli CLAUDE.md

  Rule: a clean global is silent

    @global:cleanhome
    Scenario: a clean global is silent
      * > cat ../CLAUDE.md
        """
        # Moon
        - See [notes](notes.md).
        """
      * > eli global

  Rule: a CLAUDE.md is read as an md

    @local:claudemd
    Scenario: a CLAUDE.md obeys the md rules
      * > cat moon/CLAUDE.md
        """
        # Moon

        * See [notes](pluto.md).
        """
      * > eli moon
        """
        moon/CLAUDE.md:3 bullet * must be -
        moon/CLAUDE.md:3 link pluto.md does not exist
        """

    @local:twohundred
    Scenario: a CLAUDE.md of 200 lines is silent
      * > grep -c '' CLAUDE.md
        """
        200
        """
      * > eli CLAUDE.md

    @local:frontpair
    Scenario: a front pair counts in the size of a CLAUDE.md over the limit
      * > head -n 3 CLAUDE.md
        """
        ---
        ---
        x
        """
      * > eli CLAUDE.md
        """
        CLAUDE.md:201 size 201 > 200, cut 1
        """

    Scenario: a front pair is read in full
      * > printf -- '---\n* one\n---\n' > CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:2 bullet * must be -
        """

    Scenario: a numbered item is flagged and nested or fenced lines are not
      * > printf -- '- one\n  * two\n\n```\n* x\n```\n\n1. one\n' > CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:8 bullet 1. must be -
        """

  Rule: a CLAUDE.md has 200 lines at most

    @bigclaude
    Scenario: a CLAUDE.md over the limit of lines fails
      * > ls mars
        """
        CLAUDE.md
        """
      * > eli mars
        """
        mars/CLAUDE.md:201 size 201 > 200, cut 1
        """

  Rule: a CLAUDE.md with one finding and no .eli.yml gives one line

    Scenario: a CLAUDE.md with one finding and no .eli.yml gives only that line
      * > printf -- '* one\n' > CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 bullet * must be -
        """
