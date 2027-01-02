Feature: Broken

  Broken checks a .eli.yml that eli cannot use: one that does not parse, links to nothing or to itself, or cannot be read, and a folder named like it.

  Rule: a config that does not parse is reported

    @local:badyml
    Scenario: a config that does not parse is reported
      * > cat .eli.yml
        """
        a: [unclosed
        """
      * > cat short/SKILL.md
        """
        ---
        name: short
        description: Fixture.
        ---
        """
      * > eli short
        """
        .eli.yml:1 does not parse, repair the yaml
        """

    @local:badsol
    Scenario: a word that is a pattern in a config that does not parse names the line
      * > cat .eli.yml
        """
        patterns:
          sol:
            local: {name}/CLAUDE.local.{name}.md
        """
      * > eli sol moon
        """
        .eli.yml:3 does not parse, repair the yaml
        """

    @local:brokenyml
    Scenario: a config that does not parse stops local and solo
      * > cat .eli.yml
        """
        width: [
        """
      * > eli CLAUDE.local.md
        """
        .eli.yml:1 does not parse, repair the yaml
        """
      * > eli solo moon
        """
        .eli.yml:1 does not parse, repair the yaml
        """

  Rule: a .eli.yml that links to nothing or to itself is reported

    @local:starred
    Scenario: a .eli.yml that links to nothing is reported
      * > ln -s moon/nope.yml .eli.yml
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read, its link is dead
        """

    @local:starred
    Scenario: a .eli.yml that links to itself is reported
      * > ln -s .eli.yml .eli.yml
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read, its link is dead
        """

  Rule: a folder named like the .eli.yml is reported

    @local:starred
    Scenario: a folder named .eli.yml is reported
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

  Rule: a .eli.yml that cannot be read is reported

    @local:noread @mode:.eli.yml:000
    Scenario: a .eli.yml with no read right is reported
      * > eli CLAUDE.local.md
        """
        .eli.yml cannot be read, check its permissions
        """
