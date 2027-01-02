Feature: Local keys

  The key is the word before the colon in a rule. Keys checks that it is short, and used one time in a section.

  Rule: a key is used one time in a section

    @local:twomoons
    Scenario: a key used two times is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        - moon: again
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/dupkey repeats key moon, cut the old one
        """

    @local:twocases
    Scenario: a key used again in other case is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - Tone: calm
        - tone: calm
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/dupkey repeats key tone, cut the old one
        """

    @local:twofoos
    Scenario: a key used two times under Locals is reported
      * > cat CLAUDE.local.md
        """
        ## Locals

        - foo: $HOME/.claude/skills/foo.md
        - foo: $HOME/.claude/skills/bar.md
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:4 local/dupkey repeats key foo, cut the old one
        """

    @local:nosection
    Scenario: a key used two times under no section is reported
      * > cat CLAUDE.local.md
        """
        - kld: say the result first
        - kld: say it clean
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape row is under no section, put it under a "## " section
        CLAUDE.local.md:2 local/dupkey repeats key kld, cut the old one
        """

    @local:dupkeys
    Scenario: only the real repeats of a key are reported in one file
      * > cat CLAUDE.local.md
        """
        ## Todo

        - cukes: a

        ## Rules

        - error exit: a
        - error code: b
        - cukes: b
        - Dec 21: a
        - Dec 21: b
        - 2025-12-21 10:30: a
        - 2025-12-21 10:30: b
        - moon: a
        - Dec 8: b
        - moon: c
        - mars: a
          on 2026-12-08
        - mars: b
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:10 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:11 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:12 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:13 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:15 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:16 local/dupkey repeats key moon, cut the old one
        $HOME/.claude/skills/CLAUDE.local.md:17 local/nodate has a date, cut it
        $HOME/.claude/skills/CLAUDE.local.md:19 local/dupkey repeats key mars, cut the old one
        """

  Rule: a key is short

    @local:longkey
    Scenario: a long key is reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - error exit code now: no exit-code steps
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:3 local/keylen key has more than 3 words, use 3 or less
        """

    @local:keylens
    Scenario: a dated key and a key of over 3 words are reported
      * > cat CLAUDE.local.md
        """
        ## Rules

        - error exit code: no exit-code steps
        - dec 21 2025 kld now x: keep it
        - error exit code now: no exit-code steps
        - error exit
          code now: a
        - main lane here
        """
      * > eli local
        """
        $HOME/.claude/skills/CLAUDE.local.md:4 local/nodate key has a date, use "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:5 local/keylen key has more than 3 words, use 3 or less
        $HOME/.claude/skills/CLAUDE.local.md:6 local/keyed must be "- <key>: <words>"
        $HOME/.claude/skills/CLAUDE.local.md:8 local/keyed must be "- <key>: <words>"
        """
