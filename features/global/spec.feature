Feature: Spec

  Spec prints the template of the global CLAUDE.md, mixed with the .eli.yml when there is one; a wrong .eli.yml or a third word gives an error.

  Rule: eli global spec prints the template of the global

    @global:cleanhome
    Scenario: no .eli.yml prints the shipped template
      * > ls -a
        """
        .
        ..
        """
      * > eli global spec
        """
        file: "~/.claude/CLAUDE.md"
        lines: 200
        bullets:
          mark: "-"
          max: 7
          chars: 255
        links: exist
        regions:
          Shortcuts:
            bullets:
              max: 20
        open: true
        """

    @global:specmix
    Scenario: a .eli.yml with regions and limits prints the mixed template
      * > eli global spec
        """
        file: "~/.claude/CLAUDE.md"
        lines: 150
        bullets:
          mark: "-"
          max: 5
          chars: 255
        links: exist
        regions:
          Mars:
            required: true
          Moon:
            bullets:
              max: 2
        """

    @global:speclines
    Scenario: no CLAUDE.md yet prints the template with the .eli.yml lines
      * > eli global spec
        """
        file: "~/.claude/CLAUDE.md"
        lines: 3
        bullets:
          mark: "-"
          max: 7
          chars: 255
        links: exist
        regions:
          Shortcuts:
            bullets:
              max: 20
        open: true
        """

    @global:badkey
    Scenario: a wrong .eli.yml gives its error line
      * > eli global spec
        """
        ~/.claude/.eli.yml global.bogus: unknown key
        """

    Scenario: a third word gives the usage error
      * > eli global spec x
        """
        usage: eli global [spec]
        """
