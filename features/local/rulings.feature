Feature: Swear

  Rule: a ruling has no swear word

    @local:swears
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

    @local:words
    Scenario: each flagged word is reported and words inside other words are not
      * > cat CLAUDE.local.md
        """
        ## Rules
        - moon: shitake
        - saturn: computation
        - comet: Scunthorpe
        - frank: disputa
        - mars: sht
        - sol: wtf
        - kld: pinga
        - pluto: pingas
        - venus: cojones
        - neptune: pingable cojon damn
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:6 local/swear has a swear word, cut it
        CLAUDE.local.md:7 local/swear has a swear word, cut it
        CLAUDE.local.md:8 local/swear has a swear word, cut it
        CLAUDE.local.md:9 local/swear has a swear word, cut it
        CLAUDE.local.md:10 local/swear has a swear word, cut it
        """

    @local:code
    Scenario: a swear word in code, a link label and bold is reported
      * > cat CLAUDE.local.md
        """
        ## Rules
        - comet: `shit`
        - sol: [shit](x)
        - mars: **shit**
        - venus: sh**i**t
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:2 local/swear has a swear word, cut it
        CLAUDE.local.md:3 local/swear has a swear word, cut it
        CLAUDE.local.md:4 local/swear has a swear word, cut it
        CLAUDE.local.md:5 local/swear has a swear word, cut it
        """

    @local:wrap
    Scenario: a swear word on a wrapped second line is reported at the row line
      * > cat CLAUDE.local.md
        """
        ## Rules
        - moon: the wind is strong
          pingas today
        - mars: the wind
            pingas today
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:2 local/swear has a swear word, cut it
        CLAUDE.local.md:4 local/swear has a swear word, cut it
        """

    @local:nested
    Scenario: a swear word in a nested row is not reported, only the keyed line is
      * > cat CLAUDE.local.md
        """
        ## Rules
        - mars: main lane
          - sol: shit
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keyed must be "- <key>: <words>"
        """

    @local:starswear
    Scenario: a star row with a swear word is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        * sol: shit
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 bullet * must be -
        CLAUDE.local.md:3 local/swear has a swear word, cut it
        """
