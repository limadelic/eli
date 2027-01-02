Feature: Claude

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
    Scenario: a CLAUDE.md of 200 lines gives no size finding
      * > grep -c '' CLAUDE.md
        """
        200
        """
      * > eli CLAUDE.md

    @local:frontpair
    Scenario: a front pair counts in the size of a CLAUDE.md of 201 lines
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

  Rule: a clean global is silent

    @global:cleanhome
    Scenario: a clean global is silent
      * > cat ../CLAUDE.md
        """
        # Moon
        - See [notes](notes.md).
        """
      * > eli global
