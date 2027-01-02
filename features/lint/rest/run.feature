Feature: Run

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

  Rule: a folder of three faulty files halts on a bad .eli.yml

    @local:allfiles
    Scenario: a folder of three faulty files halts on a bad .eli.yml
      * > printf -- 'a: [unclosed\n' > .eli.yml
      * > eli mars
        """
        .eli.yml:1 does not parse, repair the yaml
        """
