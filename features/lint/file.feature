Feature: Lint file

  File checks a file by the rules of its kind, such as SKILL.md or CLAUDE.md. A file that eli cannot read is reported, and so is one that eli has no rules for, unless another file has rules.

  Rule: a SKILL.md in an agents folder is checked as a skill

    @local:agentskill
    Scenario: a SKILL.md in an agents folder takes the skill name rule
      * > cat agents/SKILL.md
        """
        ---
        name: pluto
        description: Fixture.
        ---
        """
      * > cd agents
      * > eli SKILL.md
        """
        SKILL.md:2 name pluto is not its folder agents
        """

  Rule: findings come out in line order

    @local:mixed
    Scenario: findings from several rules come out in line order
      * > cat CLAUDE.local.md
        """
        ## Rules
        - moon: the human asked
        - saturn: shipped 2026-12-08
        - main lane here
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:2 local/nohuman names the human, cut the name
        CLAUDE.local.md:3 local/nodate has a date, cut it
        CLAUDE.local.md:4 local/keyed must be "- <key>: <words>"
        """

  Rule: the path prints as typed

    @local:notesdir
    Scenario: a relative path prints as typed
      * > cat notes/CLAUDE.local.md
        """
        ## Locals

        - moon pluto $HOME/.claude/skills/pluto.md
        """
      * > cd notes
      * > eli ./CLAUDE.local.md
        """
        ./CLAUDE.local.md:3 local/index row must be "- <fork name>: <abs path>"
        """

  Rule: frontmatter is checked on every file

    @local:badfront
    Scenario: frontmatter that does not parse is reported, and the next file is still checked
      * > cat mars/SKILL.md
        """
        ---
        name: [mars
        description: Fixture.
        ---
        """
      * > cat moon/SKILL.md
        """
        ---
        description: Fixture.
        ---
        """
      * > eli mars moon
        """
        mars/SKILL.md:2 frontmatter does not parse: did not find expected ',' or ']'
        moon/SKILL.md:1 name missing
        """

  Rule: a file that eli does not run is reported

    @local:moon
    Scenario: a file that eli does not run is reported
      * > ls -d notes.md
        """
        notes.md
        """
      * > eli notes.md
        """
        eli does not run "notes.md"
        """
      * > eli notes.md other.md
        """
        eli does not run "notes.md"
        eli does not run "other.md"
        """

    @local:moon
    Scenario: a file with no rules beside one that runs is silent
      * > cat CLAUDE.md
        """
        - one
        """
      * > eli CLAUDE.md notes.md

    @local:moon
    Scenario: a missing file is reported
      * > eli notes.md nope.md
        """
        no file nope.md, check the path
        """
      * > eli CLAUDE.md nope.md nothere.md
        """
        no file nope.md, check the path
        no file nothere.md, check the path
        """

  Rule: a file that is not UTF-8 is reported

    @local:mars
    Scenario: a file that is not UTF-8 is reported
      * > eli solo moon
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """
      * > eli moon/.claude/skills/moon/SKILL.md
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        """

    @local:marks
    Scenario: a file that is UTF-16 BE is reported
      * > eli moon/.claude/skills/moon/SKILL.md
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        """
