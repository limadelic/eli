Feature: Local

  Rule: eli local checks the file it is given

    @local:cli/notes
    Scenario: a named file is checked as a local
      * > cat notes.md
        """
        ## Rules

        - main lane here
        """
      * > eli local notes.md
        """
        notes.md:3 local/keyed must be "- <key>: <words>"
        """
