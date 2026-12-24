@npm
Feature: Npm

  Rule: a word that ruby does not run goes to the npm eli

    Scenario: the npm eli gives the line and the exit code of a skill over a limit
      * > touch wide/SKILL.md
        """
        ---
        name: wide
        description: Fixture.
        ---

        # Wide

        ## One

        - a

        ## Two

        - a

        ## Three

        - a

        ## Four

        - a

        ## Five

        - a

        ## Six

        - a

        ## Seven

        - a

        ## Eight

        - a
        """
      * > cd wide
      * > eli SKILL.md
        """
        SKILL.md:36 sections 8 > 7
        """
      * > echo $?
        """
        1
        """
