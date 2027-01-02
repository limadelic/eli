Feature: Lint folder

  Folder checks each md file in a folder and in the folders inside it. It follows links, and skips .git, .trash and node_modules.

  Rule: a CLAUDE.md in the current folder is checked with no path

    @local:moonlink
    Scenario: a CLAUDE.md in the current folder is checked by its bare name
      * > cat moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > cd moon
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet * must be -
        """

  Rule: a walk follows a symlinked folder

    @local:moonlink
    Scenario: a symlinked folder is checked under both names
      * > cat moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > ln -s moon pluto
      * > eli .
        """
        moon/CLAUDE.md:3 bullet * must be -
        pluto/CLAUDE.md:3 bullet * must be -
        """

    @local:moonlink
    Scenario: a folder that links back up is walked once
      * > ls moon
        """
        CLAUDE.md
        """
      * > ln -s .. moon/up
      * > eli .
        """
        moon/CLAUDE.md:3 bullet * must be -
        """

  Rule: a CLAUDE.md that is a link is read through the link

    @local:moonlink
    Scenario: a CLAUDE.md that links to a file is checked
      * > cat moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > ln -s moon/CLAUDE.md CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet * must be -
        """

    @local:moonlink
    Scenario: a CLAUDE.md that links to nothing is reported
      * > ln -s moon/nope.md CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md cannot be read, its link is dead
        """

  Rule: a walk skips .git, .trash and node_modules

    @local:moonlink
    Scenario: the folders that tools write are not walked
      * > ls moon
        """
        CLAUDE.md
        """
      * > cp -R moon .git
      * > cp -R moon .trash
      * > cp -R moon node_modules
      * > eli .
        """
        moon/CLAUDE.md:3 bullet * must be -
        """

  Rule: a file that cannot be read is reported

    @local:mars @mode:SKILL.md:000
    Scenario: a skill that cannot be read is reported and the rest is checked
      * > eli solo moon
        """
        moon/.claude/skills/moon/SKILL.md cannot be read, check its permissions
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """

    @local:mars @mode:.claude:000 @mode:locked:000 @mode:nox:644
    Scenario: a locked folder is reported one time
      * > ls -a moon
        """
        .
        ..
        .claude
        CLAUDE.md
        """
      * > eli solo moon
        """
        moon/.claude cannot be read, check its permissions
        moon/CLAUDE.md:3 bullet * must be -
        """
      * > eli .
        """
        locked cannot be read, check its permissions
        moon/.claude cannot be read, check its permissions
        nox cannot be read, check its permissions
        CLAUDE.md:3 bullet * must be -
        moon/CLAUDE.md:3 bullet * must be -
        """

    @local:mars @mode:.claude:311
    Scenario: a folder that can be entered but not listed is still checked
      * > eli solo moon
        """
        moon/.claude/skills/moon/SKILL.md is not UTF-8, save it as UTF-8
        moon solo/agent has no file .claude/agents/moon.md
        moon/CLAUDE.md:3 bullet * must be -
        """

    @local:mars @mode:nox:644
    Scenario: a locked folder for local is reported
      * > eli local .
        """
        nox cannot be read, check its permissions
        """

    @local:marks
    Scenario: a file with a mark in the middle is read
      * > eli moon/.claude/skills/sun/SKILL.md
        """
        moon/.claude/skills/sun/SKILL.md:1 description missing
        moon/.claude/skills/sun/SKILL.md:1 name missing
        """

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

  Rule: a folder of faulty files stops on a bad .eli.yml

    @local:allfiles
    Scenario: a folder of faulty files stops on a bad .eli.yml
      * > printf -- 'a: [unclosed\n' > .eli.yml
      * > eli mars
        """
        .eli.yml:1 does not parse, repair the yaml
        """
