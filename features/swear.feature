Feature: Swear

  Rule: local/swear

    Scenario: swear words hit
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: Fuck this
        - dude: the Shit happens
        - dude: PINGA
        - dude: fine
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/swear has a swear word
        CLAUDE.local.md:4 local/swear has a swear word
        CLAUDE.local.md:5 local/swear has a swear word
        """

    Scenario: words inside other words are clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: shitake
        - dude: computation
        - dude: Scunthorpe
        - dude: disputa
        """
      * > eli CLAUDE.local.md
        """
        """
