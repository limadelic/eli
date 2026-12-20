Feature: Swear

  Rule: what a local must pass

    Scenario: a ruling with a swear word is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - saturn: the Shit happens
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/swear has a swear word
        """

  Rule: local/swear

    Scenario: each line with a swear word hits
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: Fuck this
        - comet: PINGA
        - frank: fine
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/swear has a swear word
        CLAUDE.local.md:4 local/swear has a swear word
        """

    Scenario: words inside other words are clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: shitake
        - saturn: computation
        - comet: Scunthorpe
        - frank: disputa
        """
      * > eli CLAUDE.local.md
        """
        """
