Feature: Merge

  Rule: the config of the folder where eli runs merges with the config above it, and its keys win

    @local:cli/config/merge
    Scenario: the nearest steps and the bullet from above both count
      * > cat .eli.yml
        """
        steps: 5
        bullet: "*"
        """
      * > cat proj/.eli.yml
        """
        steps: 1
        """
      * > cat proj/mix/SKILL.md
        """
        ---
        name: mix
        description: Fixture.
        ---
        ## a

        - one
        - two
        """
      * > cd proj
      * > eli mix
        """
        mix/SKILL.md:7 bullet - must be *
        mix/SKILL.md:8 bullet - must be *
        mix/SKILL.md:8 steps 2 > 1, cut 1 or split the section
        """
