Feature: Long

  Rule: a line over 100 characters is named

    Scenario: a line that is too long
      * > eli pr
        """
        pr/size wip has 101 files and no done, and this line goes on for far more than one hundred characters
        """
