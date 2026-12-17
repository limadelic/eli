Feature: Swear

  Rule: local/swear

    Scenario: swear words hit
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: Fuck this
        - walter: the Shit happens
        - donny: PINGA
        - frank: fine
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/swear has a swear word
        CLAUDE.local.md:4 local/swear has a swear word
        CLAUDE.local.md:5 local/swear has a swear word
        """
      * exit 1

    Scenario: words inside other words are clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: shitake
        - walter: computation
        - donny: Scunthorpe
        - frank: disputa
        """
      * > eli CLAUDE.local.md
        """
        """
