@todo
Feature: Link

  Rule: a link to a file that does not exist is a finding

    Scenario: a link to a missing file or folder fails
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

    Scenario: a link to a file, a folder, a heading, a web page or in code is clean
      * > touch link/notes.md
        """
        """
      * > touch link/sol/notes.md
        """
        """
      * > touch link/SKILL.md
        """
        ---
        name: link
        description: Fixture.
        ---
        ## Use
        See [notes](notes.md), [part](notes.md#part), [heading](#part), [web](https://example.com/pluto) and [s](sol/).
        Notes[^2][^3][^4].
        ```
        [code](pluto.md)
        ```

        [^2]: [w](https://example.com/x)
        [^3]: just text
        [^4]: [d](./sol/) and [u](../)
        """
      * > eli link
        """
        """
