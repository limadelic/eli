Feature: Profile

  Rule: profile

    Scenario: a plain path with the local profile hits
      * > touch short/SKILL.md
        """
        ---
        name: short
        description: Fixture.
        ---
        ## Rules
        - no key
        """
      * > eli --profile local short/SKILL.md
        """
        short/SKILL.md:6 local/keyed must be "- <key>: <words>"
        """

    Scenario: a named file with the local profile hits
      * > touch notes.md
        """
        ## Rules

        - main lane here
        """
      * > eli --profile local notes.md
        """
        notes.md:3 local/keyed must be "- <key>: <words>"
        """
