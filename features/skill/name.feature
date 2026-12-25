@todo
Feature: Name

  Rule: a skill name is its folder name

    @local:wrongname
    Scenario: a name that is not its folder name is reported
      * > cat mars/SKILL.md
        """
        ---
        name: pluto
        description: Fixture.
        ---
        """
      * > eli mars
        """
        mars/SKILL.md:2 name pluto is not its folder mars
        """
