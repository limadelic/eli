Feature: Above

  Above checks the config above the folder: its keys merge with the nearest config, and a finding in it is reported with its file.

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
