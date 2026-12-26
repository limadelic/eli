Feature: Target

  Rule: a walk follows a symlinked folder

    @local:moonlink
    Scenario: a symlinked folder is checked under both names
      * > cat moon/CLAUDE.md
        """
        # Moon

        * moon
        """
      * > ln -s moon pluto
      * > eli .
        """
        ./moon/CLAUDE.md:3 bullet * > -
        ./pluto/CLAUDE.md:3 bullet * > -
        """
