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
        moon/CLAUDE.md:3 bullet * must be -
        pluto/CLAUDE.md:3 bullet * must be -
        """

    @local:moonlink
    Scenario: a folder that links back up is walked once
      * > ln -s .. moon/up
      * > eli .
        """
        moon/CLAUDE.md:3 bullet * must be -
        """

  Rule: a CLAUDE.md that is a link is read through the link

    @local:moonlink
    Scenario: a CLAUDE.md that links to a file is linted
      * > ln -s moon/CLAUDE.md CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet * must be -
        """

    @local:moonlink
    Scenario: a CLAUDE.md that links to nothing is named
      * > ln -s moon/nope.md CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md cannot be read, its link is dead
        """

  Rule: a walk skips .git, .trash and node_modules

    @local:moonlink
    Scenario: the folders that tools write are not walked
      * > cp -R moon .git
      * > cp -R moon .trash
      * > cp -R moon node_modules
      * > eli .
        """
        moon/CLAUDE.md:3 bullet * must be -
        """

  Rule: a CLAUDE.md in the current folder is checked with no path

    @local:moonlink
    Scenario: a CLAUDE.md in the current folder is linted by its bare name
      * > cd moon
      * > eli CLAUDE.md
        """
        CLAUDE.md:3 bullet * must be -
        """
