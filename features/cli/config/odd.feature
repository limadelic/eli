Feature: Odd

  Rule: a .eli.yml that links to nothing or to itself is named

    @local:cli/config/odd/starred
    Scenario: a .eli.yml that links to nothing is named
      * > ln -s moon/nope.yml .eli.yml
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read
        """

    @local:cli/config/odd/starred
    Scenario: a .eli.yml that links to itself is named
      * > ln -s .eli.yml .eli.yml
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read
        """

  Rule: a .eli.yml that cannot be read is named

    @local:cli/config/odd/noread @mode:.eli.yml:000
    Scenario: a .eli.yml with no read right is named
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read
        """

  Rule: a folder named like the .eli.yml is skipped

    @local:cli/config/odd/starred
    Scenario: a folder named .eli.yml is skipped
      * > mkdir .eli.yml
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 bullet * must be -
        """

    Scenario: a folder named .eli.yml is skipped and the search goes on past it
      * > printf 'bullet: "+"\n' > ../../.eli.yml
      * > mkdir .eli.yml
      * > mkdir mix && printf -- '---\nname: mix\ndescription: Fixture.\n---\n## a\n\n- one\n' > mix/SKILL.md
      * > eli mix
        """
        mix/SKILL.md:7 bullet - must be +
        """
