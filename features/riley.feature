Feature: Riley

  Rule: local/riley

    Scenario: riley last is clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        - walter: a lane

        ## Riley
        - dude: keep the main thing first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a fenced heading after riley is clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        ## Riley
        - dude: keep the main thing first

        ```
        # install step
        ```

        ```
        ~~~
        ```ruby
        # fake
        ```

        ~~~
        # fake
        ~~~
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: no riley section is clean
      * > touch CLAUDE.local.md
        """
        # Lanes

        ## Other
        - walter: a lane
        """
      * > eli CLAUDE.local.md
        """
        """
