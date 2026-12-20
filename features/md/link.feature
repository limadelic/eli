Feature: Link

  Rule: a link to a file that does not exist is a finding

    Scenario: a link to a missing file fails
      * > touch link/notes.md
        """
        """
      * > touch link/SKILL.md
        """
        ---
        name: link
        description: Fixture.
        ---
        ## Use
        See [missing](pluto.md).
        [a](notes.md/)
        Note[^1].

        [^1]: [b](pluto.md)
        """
      * > eli link
        """
        link/SKILL.md:6 link pluto.md does not exist
        link/SKILL.md:7 link notes.md/ does not exist
        link/SKILL.md:10 link pluto.md does not exist
        """

    Scenario: a link to a file, a heading, a web page or in code is clean
      * > touch link/notes.md
        """
        """
      * > touch link/SKILL.md
        """
        ---
        name: link
        description: Fixture.
        ---
        ## Use
        See [notes](notes.md), [part](notes.md#part), [heading](#part) and [web](https://example.com/pluto).
        ```
        [code](pluto.md)
        ```
        """
      * > eli link
        """
        """
