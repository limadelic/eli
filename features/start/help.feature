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
        usage: eli global [spec] | pr | local | rules | cukes | dsl | langs | solo | idol | fork | PATH...
        """

    @local:badsol
    Scenario: no word prints the usage with a config that does not parse
      * > cat .eli.yml
        """
        patterns:
          sol:
            local: {name}/CLAUDE.local.{name}.md
        """
      * > eli
        """
        usage: eli global [spec] | pr | local | rules | cukes | dsl | langs | solo | idol | fork | PATH...
        """

    @local:badsol
    Scenario: an unknown word with a config that does not parse names the line
      * > cat .eli.yml
        """
        patterns:
          sol:
            local: {name}/CLAUDE.local.{name}.md
        """
      * > eli skill
        """
        .eli.yml:3 does not parse, repair the yaml
        """
