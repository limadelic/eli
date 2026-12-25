@todo
Feature: Body

  Rule: an agent obeys the body rules of a skill

    Scenario: an agent obeys the body rules of a skill
      * > touch .eli.yml
        """
        sections: 1
        """
      * > touch agents/mars.md
        """
        ---
        name: mars
        description: Fixture.
        ---
        ## a

        * one

        ## b
        """
      * > eli agents
        """
        agents/mars.md:7 bullet * > -
        agents/mars.md:9 sections 2 > 1
        """
