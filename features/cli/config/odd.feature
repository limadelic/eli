Feature: Odd

  Rule: a .eli.yml that links to nothing or to itself is named

    @local:starred
    Scenario: a .eli.yml that links to nothing is named
      * > ln -s moon/nope.yml .eli.yml
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read, its link is dead
        """

    @local:starred
    Scenario: a .eli.yml that links to itself is named
      * > ln -s .eli.yml .eli.yml
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read, its link is dead
        """

  Rule: a .eli.yml that cannot be read is named

    @local:noread @mode:.eli.yml:000
    Scenario: a .eli.yml with no read right is named
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read, check its permissions
        """

  Rule: a folder named like the .eli.yml is named

    @local:starred
    Scenario: a folder named .eli.yml is named
      * > mkdir .eli.yml
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read, it is a folder
        CLAUDE.local.md:3 bullet * must be -
        """

    @local:plainmix
    Scenario: a folder named .eli.yml is skipped and the search goes on past it
      * > printf 'bullet: "+"\n' > ../../.eli.yml
      * > mkdir .eli.yml
      * > cat mix/SKILL.md
        """
        ---
        name: mix
        description: Fixture.
        ---
        ## a

        - one
        """
      * > eli mix
        """
        .eli.yml cannot be read, it is a folder
        mix/SKILL.md:7 bullet - must be +
        """
