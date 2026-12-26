Feature: Global config

  Rule: a fault of a config above the folder names its file

    @global:globalyml
    Scenario: a global config that does not parse is named by its path
      * > cat ../.eli.yml
        """
        global: [
        """
      * > eli global
        """
        ~/.claude/.eli.yml does not parse
        """
