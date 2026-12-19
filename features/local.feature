Feature: Local

  Rule: which local is checked

    Scenario: the local of this folder is checked
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: Fuck this
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/swear has a swear word
        """
      * > echo $?
        """
        1
        """

    Scenario: the local of a fork is checked by its name
      * > touch CLAUDE.local.luna.md
        """
        # Lanes

        - luna: Fuck this
        """
      * > eli local fork luna
        """
        CLAUDE.local.luna.md:3 local/swear has a swear word
        """
      * > echo $?
        """
        1
        """

    Scenario: a missing local is reported
      * > eli local fork luna
        """
        no file CLAUDE.local.luna.md
        """
      * > echo $?
        """
        2
        """

    Scenario: a fork with no name is refused
      * > eli local fork
        """
        usage: eli local [fork <name>]
        """
      * > echo $?
        """
        2
        """

  Rule: what a local must pass

    Scenario: a clean local passes
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: main lane
        """
      * > eli local
        """
        """
      * > echo $?
        """
        0
        """

    Scenario: a ruling with no key is reported
      * > touch CLAUDE.local.md
        """
        ## Lanes

        - main lane here
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """
      * > echo $?
        """
        1
        """

    Scenario: a ruling with no words is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        - error exit:
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """
      * > echo $?
        """
        1
        """

    Scenario: a key of more than 3 words is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        - error exit code now: no exit-code steps
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/keylen key has more than 3 words
        """
      * > echo $?
        """
        1
        """

    Scenario: a ruling with a date is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: shipped 2026-12-08
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/nodate has a date
        """
      * > echo $?
        """
        1
        """

    Scenario: a ruling that names the human is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: the human asked
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/nohuman names the human
        """
      * > echo $?
        """
        1
        """

    Scenario: a ruling with a swear word is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        - walter: the Shit happens
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/swear has a swear word
        """
      * > echo $?
        """
        1
        """

    Scenario: a key used two times is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: main lane

        ## Notes

        - dude: again
        """
      * > eli local
        """
        CLAUDE.local.md:7 local/dupkey repeats key dude
        """
      * > echo $?
        """
        1
        """

    Scenario: a local of more than 40 lines is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        - lane01: a lane
        - lane02: a lane
        - lane03: a lane
        - lane04: a lane
        - lane05: a lane
        - lane06: a lane
        - lane07: a lane
        - lane08: a lane
        - lane09: a lane
        - lane10: a lane
        - lane11: a lane
        - lane12: a lane
        - lane13: a lane
        - lane14: a lane
        - lane15: a lane
        - lane16: a lane
        - lane17: a lane
        - lane18: a lane
        - lane19: a lane
        - lane20: a lane
        - lane21: a lane
        - lane22: a lane
        - lane23: a lane
        - lane24: a lane
        - lane25: a lane
        - lane26: a lane
        - lane27: a lane
        - lane28: a lane
        - lane29: a lane
        - lane30: a lane
        - lane31: a lane
        - lane32: a lane
        - lane33: a lane
        - lane34: a lane
        - lane35: a lane
        - lane36: a lane
        - lane37: a lane
        - lane38: a lane
        - lane39: a lane
        - lane40: a lane
        - lane41: a lane
        - lane42: a lane
        - lane43: a lane
        """
      * > eli local
        """
        CLAUDE.local.md:41 local/cap over 40 lines
        """
      * > echo $?
        """
        1
        """

    Scenario: a Riley section that is not last is reported
      * > touch CLAUDE.local.md
        """
        # Lanes

        ## Riley
        - dude: keep the main thing first

        ## Other
        - walter: a lane
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/riley riley is not the last section
        """
      * > echo $?
        """
        1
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
      * > echo $?
        """
        1
        """
