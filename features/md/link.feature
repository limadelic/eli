@todo
Feature: Link

  Rule: a link goes to a file that is there

    @local:link
    Scenario: a link to a missing file is reported
      * > cat link/notes.md
        """
        # Notes
        """
      * > cat link/SKILL.md
        """
        ---
        name: link
        description: Fixture.
        ---
        ## Use
        See [missing](pluto.md).
        [a](notes.md/)
        See [notes](notes.md).
        """
      * > eli link
        """
        link/SKILL.md:6 link pluto.md does not exist
        link/SKILL.md:7 link notes.md/ does not exist
        """
