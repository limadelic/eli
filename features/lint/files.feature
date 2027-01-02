Feature: Lint files

  Files checks more than one path in one command.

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
