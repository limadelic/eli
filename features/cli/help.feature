Feature: Help

  Rule: help names the words eli runs

    Scenario: the usage line
      * > eli help
        """
        usage: eli global | pr | local | rules | cukes | langs | solo | idol | fork | PATH...
        """
