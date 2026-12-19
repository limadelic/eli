Feature: Local

  Rule: which local is checked

    Scenario: the local of this folder is checked
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: Fuck this
        """
      * > eli local
        """
        skills/CLAUDE.local.md:3 local/swear has a swear word
        """

    Scenario: the local of a fork is checked by its name
      * > touch CLAUDE.local.luna.md
        """
        ## Rules

        - luna: Fuck this
        """
      * > eli local fork luna
        """
        CLAUDE.local.luna.md:3 local/swear has a swear word
        """

    Scenario: a missing local is reported
      * > eli local fork luna
        """
        no file $HOME/.claude/skills/CLAUDE.local.luna.md
        """

    Scenario: a folder with no local is reported
      * > eli local
        """
        no file $HOME/.claude/skills/CLAUDE.local.md
        """

    Scenario: a folder with the name of a local is not a local
      * > touch CLAUDE.local.md/notes.md
        """
        - dude: main lane
        """
      * > eli local
        """
        no file $HOME/.claude/skills/CLAUDE.local.md
        """

    Scenario: a fork with no name is refused
      * > eli local fork
        """
        usage: eli local [fork <name>]
        """

    Scenario: the checked file is named
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: Fuck this
        """
      * > touch deep/CLAUDE.local.md
        """
        ## Rules

        - dude: main lane
        """
      * > cd deep
      * > eli local
        """
        skills/deep/CLAUDE.local.md is clean
        """

  Rule: what a local must pass

    Scenario: a clean local passes
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: main lane
        """
      * > eli local
        """
        skills/CLAUDE.local.md is clean
        """

    Scenario: a ruling with no key is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - main lane here
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a ruling with no words is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit:
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    Scenario: a key of more than 3 words is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - error exit code now: no exit-code steps
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keylen key has more than 3 words
        """

    Scenario: a ruling with a date is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: shipped 2026-12-08
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/nodate has a date
        """

    Scenario: a ruling that names the human is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: the human asked
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/nohuman names the human
        """

    Scenario: a ruling with a swear word is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - walter: the Shit happens
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/swear has a swear word
        """

    Scenario: a key used two times is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - dude: main lane
        - dude: again
        """
      * > eli local
        """
        CLAUDE.local.md:4 local/dupkey repeats key dude
        """

    Scenario: a Locals row with no absolute path is reported
      * > touch CLAUDE.local.md
        """
        # Locals

        - luna: skills/luna.md
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/index row is not a path
        """

  Rule: what shape a local has

    Scenario: a local with riley, todo and rules passes
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Todo

        - cukes: write the shape of a local

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        skills/CLAUDE.local.md is clean
        """

    Scenario: a local with no todo passes
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        skills/CLAUDE.local.md is clean
        """

    Scenario: a section in the wrong order is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say the result first

        ## Riley

        - "Get eli local done."
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Riley" must be before "## Rules"
        """

    Scenario: an unknown section is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Lanes

        - walter: the ls branch

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Lanes" is not a section, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: rows under no section is reported
      * > touch CLAUDE.local.md
        """
        # luna

        - dude: first row
        - walter: second row

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/shape row is under no section, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: more than 10 todos is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Todo

        - todo 1: write a cuke
        - todo 2: write a cuke
        - todo 3: write a cuke
        - todo 4: write a cuke
        - todo 5: write a cuke
        - todo 6: write a cuke
        - todo 7: write a cuke
        - todo 8: write a cuke
        - todo 9: write a cuke
        - todo 10: write a cuke
        - todo 11: write a cuke

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:17 local/cap over 10 todos
        """

    Scenario: more than 50 rules is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - rule 1: keep it small
        - rule 2: keep it small
        - rule 3: keep it small
        - rule 4: keep it small
        - rule 5: keep it small
        - rule 6: keep it small
        - rule 7: keep it small
        - rule 8: keep it small
        - rule 9: keep it small
        - rule 10: keep it small
        - rule 11: keep it small
        - rule 12: keep it small
        - rule 13: keep it small
        - rule 14: keep it small
        - rule 15: keep it small
        - rule 16: keep it small
        - rule 17: keep it small
        - rule 18: keep it small
        - rule 19: keep it small
        - rule 20: keep it small
        - rule 21: keep it small
        - rule 22: keep it small
        - rule 23: keep it small
        - rule 24: keep it small
        - rule 25: keep it small
        - rule 26: keep it small
        - rule 27: keep it small
        - rule 28: keep it small
        - rule 29: keep it small
        - rule 30: keep it small
        - rule 31: keep it small
        - rule 32: keep it small
        - rule 33: keep it small
        - rule 34: keep it small
        - rule 35: keep it small
        - rule 36: keep it small
        - rule 37: keep it small
        - rule 38: keep it small
        - rule 39: keep it small
        - rule 40: keep it small
        - rule 41: keep it small
        - rule 42: keep it small
        - rule 43: keep it small
        - rule 44: keep it small
        - rule 45: keep it small
        - rule 46: keep it small
        - rule 47: keep it small
        - rule 48: keep it small
        - rule 49: keep it small
        - rule 50: keep it small
        - rule 51: keep it small
        """
      * > eli local
        """
        CLAUDE.local.md:57 local/cap over 50 rules
        """

    Scenario: a line of more than 200 characters is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word word abcd
        """
      * > eli local
        """
        CLAUDE.local.md:7 local/linelen over 200 characters
        """
