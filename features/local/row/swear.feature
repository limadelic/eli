Feature: Swear

  Rule: a ruling has no swear word

    @local:rows/swears
    Scenario: each line with a swear word is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: Fuck this
        - comet: SHIT
        - frank: fine
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/swear has a swear word, cut it
        CLAUDE.local.md:4 local/swear has a swear word, cut it
        """
