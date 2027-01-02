Feature: Nohuman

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
    Scenario: only a name in a dated key is not reported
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
