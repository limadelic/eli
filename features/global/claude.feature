Feature: Claude

  Rule: a CLAUDE.md is read as an md

    @local:claudemd
    Scenario: a CLAUDE.md obeys the md rules
      * > cat moon/CLAUDE.md
        """
        # Moon

        * See [notes](pluto.md).
        """
      * > eli moon
        """
        moon/CLAUDE.md:3 bullet * must be -
        moon/CLAUDE.md:3 link pluto.md does not exist
        """

  Rule: a clean global is silent

    @global:cleanhome
    Scenario: a clean global is silent
      * > eli global
        """
        """
