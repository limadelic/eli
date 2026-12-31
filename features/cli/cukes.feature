Feature: Cukes

  Rule: eli cukes names the cuke lines that a person cannot read

    @local:sample
    Scenario: the three lines of a feature are named
      * > eli cukes
        """
        features/sample.feature:7 raw JSON, write the words that the user reads
        features/sample.feature:11 nothing is shown, add the output that proves it
        features/sample.feature:18 raw JSON, write the words that the user reads
        """

    @local:twins
    Scenario: two scenarios with the same steps and output are named
      * > eli cukes
        """
        features/twins.feature:11 same steps and output as line 5, show what is different
        """

    @local:long
    Scenario: a line over 100 characters is named
      * > eli cukes
        """
        features/long.feature:8 line 101 > 100, write a shorter one
        """

    @local:clean
    Scenario: a clean feature prints nothing
      * > cat features/clean.feature
        """
        Feature: Clean

          Rule: a scenario with no command is silent

            Scenario: a scenario with no command
              * the words say what is meant
        """
      * > eli cukes

  Rule: eli cukes needs a features folder or a path that exists, and one path

    Scenario: a folder with no features is named
      * > eli cukes
        """
        no file features
        """

    Scenario: a missing path is named
      * > eli cukes nope
        """
        no file nope
        """

    Scenario: more than one path prints the usage
      * > eli cukes a b
        """
        usage: cukes takes one path
        """
