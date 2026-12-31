Feature: Twins

  Rule: two scenarios with the same steps and output are named

    Scenario: a first way
      * > eli pr
        """
        pr/main is missing
        """

    Scenario: a second way
      * > eli pr
        """
        pr/main is missing
        """
