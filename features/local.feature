Feature: Local

  Rule: which local is checked

    Scenario: the local of this folder is checked
      * > touch CLAUDE.local.md
        """
        # Lanes

        - dude: Fuck this
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/swear has a swear word
        """
      * > echo $?
        """
        1
        """

    Scenario: the local of a fork is checked by its name
      * > touch CLAUDE.local.luna.md
        """
        # Lanes

        - luna: Fuck this
        """
      * > eli local fork luna
        """
        CLAUDE.local.luna.md:3 local/swear has a swear word
        """
      * > echo $?
        """
        1
        """

    Scenario: a missing local is reported
      * > eli local fork luna
        """
        no file CLAUDE.local.luna.md
        """
      * > echo $?
        """
        2
        """

    Scenario: a fork with no name is refused
      * > eli local fork
        """
        usage: eli local [fork <name>]
        """
      * > echo $?
        """
        2
        """
