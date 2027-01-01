Feature: Help

  Rule: help names the words eli runs

    Scenario: the usage line
      * > eli help
        """
        usage: eli global [spec] | pr | local | rules | cukes | dsl | langs | solo | idol | fork | PATH...
        """
