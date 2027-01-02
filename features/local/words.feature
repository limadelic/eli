Feature: Local words

  A rule in a local is one line that the dude must keep. Words reports a swear word, a date or the name of the human in it.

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

  Rule: a ruling has no date

    @local:numdate
    Scenario: a ruling with a numbered date is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: shipped 8/12/2026
        - mars: shipped 08.12.2026
        - saturn: release 12/08
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date, cut it
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nodate has a date, cut it
        """

    @local:dates
    Scenario: a ruling with a date is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: shipped 2026-12-08
        - mars: asked Dec 8
        - saturn: release 1.2.3
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date, cut it
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nodate has a date, cut it
        """

    @local:starnodate
    Scenario: a star row with a date without a year is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        * sol: on 12 dec
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 bullet * must be -
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate has a date, cut it
        """

  Rule: a ruling does not name the human

    @local:human
    Scenario: a ruling that names the human is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        - mars: The Human asked
        - saturn: the humane way
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nohuman names the human, cut the name
        """

    @local:datedkey
    Scenario: a name in a dated key is reported at its line
      * > cat CLAUDE.local.md
        """
        ## Rules

        - Dec 21 2025, the human: keep it
        - Dec 21 2025: the human said keep
        - 2025-12-21 10:30: the human said keep
        - the human now: keep it
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:5 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:5 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:6 local/nohuman names the human, cut the name
        """

    @local:marked
    Scenario: the name in code, a link label, bold or a wrapped line is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - saturn: humans first
        - moon: `the human`
        - sol: [the human](x)
        - mars: **the human**
        - venus: the wind is strong
          the human
        - pluto: the **human** said so
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:5 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:6 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:7 local/nohuman names the human, cut the name
        $HOME/.claude/skills/CLAUDE.local.md:9 local/nohuman names the human, cut the name
        """
