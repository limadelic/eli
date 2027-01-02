Feature: Link files

  Link checks each link of an md file: it goes to a file that is there. A link target with a null byte is shown with \0.

  Rule: a link goes to a file that is there

    @local:linked
    Scenario: a link to a missing file is reported
      * > cat link/notes.md
        """
        # Notes
        """
      * > cat link/SKILL.md
        """
        ---
        name: link
        description: Fixture.
        ---
        ## Use
        See [missing](pluto.md).
        [a](notes.md/)
        See [notes](notes.md).
        """
      * > eli link
        """
        link/SKILL.md:6 link pluto.md does not exist
        link/SKILL.md:7 link notes.md/ does not exist
        """

  Rule: a named root link goes to a file that is there

    @local:named
    Scenario: a named root link to a missing file is reported
      * > grep -n pluto link/SKILL.md
        """
        7:See [missing](${CLAUDE_SKILL_DIR}/pluto.md).
        9:See [missing](${CLAUDE_PLUGIN_ROOT}/pluto.md).
        """
      * > eli link
        """
        link/SKILL.md:7 link ${CLAUDE_SKILL_DIR}/pluto.md does not exist
        link/SKILL.md:9 link ${CLAUDE_PLUGIN_ROOT}/pluto.md does not exist
        """

  Rule: a null byte in a link target is shown as \0

    Scenario: a null byte in a link target is shown as \0
      * > printf -- '- [a](a\0b.md)\n' > CLAUDE.md
      * > eli CLAUDE.md
        """
        CLAUDE.md:1 link a\0b.md does not exist
        """
