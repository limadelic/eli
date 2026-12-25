Feature: Target

  Rule: a missing path is reported

    @todo
    Scenario: a missing file is reported
      * > eli nothere.md
        """
        no file nothere.md
        """

    @todo
    Scenario: a missing file stops the check of the others
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: the human asked
        """
      * > eli CLAUDE.local.md nothere.md
        """
        no file nothere.md
        """

    @todo
    Scenario: all missing files are reported in one stop
      * > eli nope.md nothere.md
        """
        no file nope.md
        no file nothere.md
        """

    Scenario: an unreadable file is reported on stderr
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > chmod 000 CLAUDE.local.md
      * > eli CLAUDE.local.md 2>&1 >/dev/null
        """
        CLAUDE.local.md cannot be read
        """

    @todo
    Scenario: a folder that cannot be read is reported on stderr
      * > touch CLAUDE.md
        """
        # Moon

        * moon
        """
      * > touch locked/notes.txt
        """
        moon
        """
      * > chmod 000 locked
      * > eli . 2>&1 >/dev/null
        """
        ./locked cannot be read
        """

    @todo
    Scenario: the walk runs past a folder that cannot be read
      * > touch CLAUDE.md
        """
        # Moon

        * moon
        """
      * > touch locked/notes.txt
        """
        moon
        """
      * > chmod 000 locked
      * > eli . 2>/dev/null
        """
        ./CLAUDE.md:3 bullet * > -
        """

    @todo
    Scenario: a walk reports a folder it cannot enter
      * > touch CLAUDE.md
        """
        # Moon

        * moon
        """
      * > touch nox/SKILL.md
        """
        ---
        name: nox
        description: Fixture.
        ---
        """
      * > chmod 644 nox
      * > eli . 2>&1 | sort
        """
        ./CLAUDE.md:3 bullet * > -
        ./nox cannot be read
        """

    Scenario: a walk follows a symlinked folder
      * > touch moon/CLAUDE.md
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

    Scenario: a walk ends on a symlink loop
      * > touch CLAUDE.md
        """
        # Moon

        * moon
        """
      * > ln -s . nova
      * > eli . 2>&1 | wc -l
        """
        1
        """

    Scenario: a walk on a symlink loop
      * > touch CLAUDE.md
        """
        # Moon

        * moon
        """
      * > ln -s . sol
      * > eli .
        """
        ./CLAUDE.md:3 bullet * > -
        """
