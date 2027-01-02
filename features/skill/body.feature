Feature: Body

  Rule: an agent obeys the body rules of a skill

    @local:agentbody
    Scenario: an agent obeys the body rules of a skill
      * > cat .eli.yml
        """
        sections: 1
        """
      * > cat agents/mars.md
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
        agents/mars.md:7 bullet * must be -
        agents/mars.md:9 sections 2 > 1, cut or merge 1
        """
