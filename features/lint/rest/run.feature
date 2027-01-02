Feature: Run

  Rule: a folder named like an md file is skipped

    @local:agentdir
    Scenario: a folder named like an md file in an agents folder is skipped
      * > ls agents/pluto.md
        """
        notes.txt
        """
      * > eli agents

  Rule: a SKILL.md in an agents folder does not check skills

    @local:agentneedy
    Scenario: a SKILL.md in an agents folder with a missing skill is silent
      * > cd .claude/agents
      * > cat SKILL.md
        """
        ---
        name: agents
        description: x
        skills:
          - pluto
        ---
        """
      * > eli SKILL.md

  Rule: a null byte in a link target is shown as \0

    Scenario: a null byte in a link target is shown as \0
      * > printf -- '- [a](a\0b.md)\n' > CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 link a\0b.md does not exist
        """

  Rule: a clean CLAUDE.md alone is silent

    @local:cleanmd
    Scenario: a clean CLAUDE.md alone is silent
      * > cat CLAUDE.md
        """
        - one
        """
      * > eli CLAUDE.md

  Rule: the paths are read in order, ignoring case

    @local:caseorder
    Scenario: the paths are read in order, ignoring case
      * > eli Moon/CLAUDE.md mars/CLAUDE.md
        """
        mars/CLAUDE.md:1 bullet * must be -
        Moon/CLAUDE.md:1 bullet * must be -
        """

  Rule: a file given two times is checked two times

    Scenario: a file given two times is checked two times
      * > printf -- '* a [x](mars.md)\n' > CLAUDE.md
      * > eli CLAUDE.md CLAUDE.md
        """
        CLAUDE.md:1 bullet * must be -
        CLAUDE.md:1 bullet * must be -
        CLAUDE.md:1 link mars.md does not exist
        CLAUDE.md:1 link mars.md does not exist
        """

  Rule: a SKILL.md and a CLAUDE.md given as two words are both checked

    @local:pairfiles
    Scenario: a SKILL.md and a CLAUDE.md given as two words are both checked
      * > eli mars/SKILL.md mars/CLAUDE.md
        """
        mars/CLAUDE.md:1 bullet * must be -
        mars/SKILL.md:2 name moon is not its folder mars
        """

  Rule: an agent file given by its path is checked by the agent name rule

    @local:agentcolon
    Scenario: an agent file given by its path with a colon in its name is reported
      * > eli agents/pluto.md
        """
        agents/pluto.md:2 name mars:sol has a colon
        """

  Rule: a folder of three clean files is silent

    @local:cleanfiles
    Scenario: a folder of three clean files is silent
      * > ls mars
        """
        CLAUDE.local.md
        CLAUDE.md
        SKILL.md
        """
      * > eli mars

  Rule: eli . checks an agent md file and skips the other md files

    @local:skipnotes
    Scenario: eli . checks an agent md file beside a notes md file that is skipped
      * > eli .
        """
        agents/x.md:1 name missing
        """

  Rule: a CLAUDE.md with one finding and no .eli.yml gives only that line

    Scenario: a CLAUDE.md with one finding and no .eli.yml gives only that line
      * > printf -- '* one\n' > CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 bullet * must be -
        """

  Rule: a SKILL.md in its own folder does not check its skills

    @local:needy/skill
    Scenario: a SKILL.md in its own folder with a missing skill is silent
      * > cat moon/SKILL.md
        """
        ---
        name: moon
        description: x
        skills:
          - pluto
        ---
        """
      * > eli moon/SKILL.md

  Rule: a folder of three faulty files halts on a bad .eli.yml

    @local:allfiles
    Scenario: a folder of three faulty files halts on a bad .eli.yml
      * > printf -- 'a: [unclosed\n' > .eli.yml
      * > eli mars
        """
        .eli.yml:1 does not parse, repair the yaml
        """

  Rule: an agent is run from its own folder and checks its skills

    @local:needy/agent
    Scenario: an agent given by its name from its own folder checks its skills
      * > cd moon/.claude/agents
      * > cat mars.md
        """
        ---
        name: mars
        description: x
        skills:
          - pluto
        ---
        """
      * > eli mars.md
        """
        mars.md:5 skills pluto does not exist
        """
