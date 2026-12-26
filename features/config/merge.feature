@todo
Feature: Merge

  Rule: the config of the folder wins over the config above it

    @local:merge
    Scenario: the nearest config sets the limit
      * > cat .eli.yml
        """
        steps: 5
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
        mix/SKILL.md:8 steps 2 > 1
        """
