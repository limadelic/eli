Feature: Global links

  Rule: a relative link in the global CLAUDE.md is a file that exists

    @global:global/links/globallink
    Scenario: a link to a missing file is reported
      * > cat ../CLAUDE.md
        """
        # Core rules
        # Pro
        - See [moon](moon.md).
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Pro link moon.md is not there
        """

    @global:global/links/linkfiles
    Scenario: links to real files, folders, paths and fenced code give no finding
      * > eli global

    @global:global/links/linkmissing
    Scenario: links to missing files and folders give a finding on their line
      * > eli global
        """
        ~/.claude/CLAUDE.md:3 Pro link notes.md/ is not there
        ~/.claude/CLAUDE.md:4 Pro link sol/ is not there
        ~/.claude/CLAUDE.md:5 Pro link moon.md is not there
        ~/.claude/CLAUDE.md:6 Pro link a%00b.md is not there
        ~/.claude/CLAUDE.md:8 Pro link my file.md is not there
        ~/.claude/CLAUDE.md:12 Pro link moon.md is not there
        ~/.claude/CLAUDE.md:14 Pro link moon.md is not there
        """
