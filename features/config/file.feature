Feature: Config file

  File is the .eli.yml, the config of eli: it merges with the one in the folder above, and its own keys win. A config that eli cannot read is reported.

  Rule: a config merges with the config above; its keys win

    @local:merge
    Scenario: the nearest steps and the bullet from above both count
      * > cat .eli.yml
        """
        steps: 5
        bullet: "*"
        """
      * > cat proj/.eli.yml
        """
        steps: 1
        """
      * > cat proj/mix/SKILL.md
        """
        ---
        name: mix
        description: Fixture.
        ---
        ## a

        - one
        - two
        """
      * > cd proj
      * > eli mix
        """
        mix/SKILL.md:7 bullet - must be *
        mix/SKILL.md:8 bullet - must be *
        mix/SKILL.md:8 steps 2 > 1, cut 1 or split the section
        """

  Rule: a finding of a config above the folder names its file

    @global:globalyml
    Scenario: a global config that does not parse is reported by its path
      * > cat ../.eli.yml
        """
        global: [
        """
      * > eli global
        """
        ~/.claude/.eli.yml:1 does not parse, repair the yaml
        """

    @global:taggedhome
    Scenario: a tag in a global config is reported by its path
      * > cat ../.eli.yml
        """
        x: !foo 1
        y: !!binary /w==
        """
      * > eli global
        """
        ~/.claude/.eli.yml has a tag !foo, eli takes no tags
        ~/.claude/.eli.yml has a tag !!binary, eli takes no tags
        """

    @global:badkey
    Scenario: a bad key in the global section is reported by its path
      * > cat ../.eli.yml
        """
        global:
          bogus: 1
        """
      * > eli global
        """
        ~/.claude/.eli.yml global.bogus: unknown key
        """

    @global:badtop
    Scenario: an unknown key at the top of the global config is reported by its path
      * > cat ../.eli.yml
        """
        globl: 1
        """
      * > eli global
        """
        ~/.claude/.eli.yml unknown key globl
        """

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
