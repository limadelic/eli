Feature: Global config

  Rule: a finding of a config above the folder names its file

    @global:global/config/globalyml
    Scenario: a global config that does not parse is named by its path
      * > cat ../.eli.yml
        """
        global: [
        """
      * > eli global
        """
        ~/.claude/.eli.yml does not parse
        """

    @global:global/config/taggedhome
    Scenario: a tag in a global config is named by its path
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

    @global:global/config/badkey
    Scenario: a bad key in the global section is named by its path
      * > eli global
        """
        ~/.claude/.eli.yml global.bogus: unknown key
        """
