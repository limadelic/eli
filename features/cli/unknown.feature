Feature: Unknown

  Rule: eli names a word that it does not run

    Scenario: a word that eli does not run is named
      * > eli skill
        """
        eli does not run "skill"
        """

    Scenario: no word prints the usage
      * > eli
        """
        usage: eli global [spec] | pr | local | rules | cukes | langs | solo | idol | fork | PATH...
        """
