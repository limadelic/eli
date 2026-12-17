Feature: Cap

  Rule: local/cap

    Scenario: exactly 40 lines is clean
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
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: 45 lines hits once at line 41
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
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:41 local/cap over 40 lines
        """
      * exit 1
