Feature: File

  File checks one file or a folder of files: each file is read by its own rules, and a file that eli cannot run, read or parse is named.

  Rule: each file of a folder is checked by its own rules

    @local:allfiles
    Scenario: a skill, a CLAUDE.md and a local in one folder
      * > ls mars
        """
        CLAUDE.local.md
        CLAUDE.md
        SKILL.md
        """
      * > eli mars
        """
        mars/CLAUDE.local.md:5 local/keyed must be "- <key>: <words>"
        mars/CLAUDE.md:3 bullet * must be -
        mars/SKILL.md:2 name pluto is not its folder mars
        """

  Rule: a folder of clean files is silent

    @local:cleanfiles
    Scenario: a folder of clean files is silent
      * > ls mars
        """
        CLAUDE.local.md
        CLAUDE.md
        SKILL.md
        """
      * > eli mars

  Rule: a folder named like an md file is skipped

    @local:agentdir
    Scenario: a folder named like an md file in an agents folder is skipped
      * > ls agents/pluto.md
        """
        notes.txt
        """
      * > eli agents

  Rule: the paths are read in order, ignoring case

    @local:caseorder
    Scenario: the paths are read in order, ignoring case
      * > ls Moon
        """
        CLAUDE.md
        """

      * > eli Moon/CLAUDE.md mars/CLAUDE.md
        """
        mars/CLAUDE.md:1 bullet * must be -
        Moon/CLAUDE.md:1 bullet * must be -
        """

  Rule: a file given two times is checked two times

    Scenario: a file given two times is checked two times
      * > ls
      * > printf -- '* a [x](mars.md)\n' > CLAUDE.md
      * > eli CLAUDE.md CLAUDE.md
        """
        CLAUDE.md:1 bullet * must be -
        CLAUDE.md:1 bullet * must be -
        CLAUDE.md:1 link mars.md does not exist
        CLAUDE.md:1 link mars.md does not exist
        """

  Rule: a SKILL.md and a CLAUDE.md in one command are both checked

    @local:pairfiles
    Scenario: a SKILL.md and a CLAUDE.md given as two words are both checked
      * > ls mars
        """
        CLAUDE.md
        SKILL.md
        """
      * > eli mars/SKILL.md mars/CLAUDE.md
        """
        mars/CLAUDE.md:1 bullet * must be -
        mars/SKILL.md:2 name moon is not its folder mars
        """

  Rule: a folder with no md file is checked

    @local:moon
    Scenario: solo names the files that an empty folder lacks
      * > ls moon
        """
        notes.txt
        """
      * > eli solo moon
        """
        moon solo/claude has no file CLAUDE.md
        moon solo/skill has no file .claude/skills/moon/SKILL.md
        moon solo/agent has no file .claude/agents/moon.md
        """

    @local:moon
    Scenario: a folder with no md file names nothing to check
      * > ls agents
        """
        notes.txt
        """
      * > eli agents
        """
        nothing to check in agents
        """

    @local:moon
    Scenario: a clean folder is silent
      * > cat solo/CLAUDE.md
        """
        # Solo
        """
      * > eli ./solo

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
      * > ls
        """
        agents
        CLAUDE.md
        mars
        moon
        notes.md
        other.md
        SKILL.md
        solo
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

  Rule: a folder of faulty files stops on a bad .eli.yml

    @local:allfiles
    Scenario: a folder of faulty files stops on a bad .eli.yml
      * > printf -- 'a: [unclosed\n' > .eli.yml
      * > eli mars
        """
        .eli.yml:1 does not parse, repair the yaml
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
