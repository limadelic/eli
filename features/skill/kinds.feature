Feature: Kinds

  Rule: each file of a folder is checked by its kind

    @local:cli/run/kinds/allkinds
    Scenario: a skill, a CLAUDE.md and a local in one folder
      * > eli mars
        """
        mars/CLAUDE.local.md:5 local/keyed must be "- <key>: <words>"
        mars/CLAUDE.md:3 bullet * must be -
        mars/SKILL.md:2 name pluto is not its folder mars
        """
