Feature: Cukes

  Cukes names the lines that a person cannot read, and a clean feature prints nothing. Dsl adds a step only in a terminal.

  Rule: eli cukes names the cuke lines that a person cannot read

    @local:clean
    Scenario: a clean feature is silent
      * > cat features/clean.feature
        """
        Feature: Clean

          Rule: a scenario with no command is silent

            Scenario: a scenario with no command
              * the words say what is meant
        """
      * > ls features
        """
        clean.feature
        """
      * > eli cukes

    @local:json/json
    Scenario: a step with raw JSON is reported
      * > grep -c '{' features/json.feature

        """
        1
        """

      * > eli cukes
        """
        features/json.feature:6 raw JSON, write the words that the user reads
        """

    @local:json/jsoncode
    Scenario: raw JSON that holds code is reported as raw JSON
      * > grep -c '{' features/jsoncode.feature

        """
        1
        """

      * > eli cukes
        """
        features/jsoncode.feature:6 raw JSON, write the words that the user reads
        """

    @local:json/jsonlines
    Scenario: raw JSON over more lines is reported
      * > grep -c '{' features/jsonlines.feature

        """
        1
        """

      * > eli cukes
        """
        features/jsonlines.feature:6 raw JSON, write the words that the user reads
        """

    @local:program
    Scenario: a step with program code is reported
      * > grep -n '|' features/program.feature
        """
        4:    * > moon | sort
        """

      * > eli cukes
        """
        features/program.feature:4 program code, write a command with a plain name
        """

    @local:silent
    Scenario: a scenario with no output is reported
      * > cat features/silent.feature
        """
        Feature: Silent

          Scenario: no answer
            * > moon
        """
      * > eli cukes
        """
        features/silent.feature:3 nothing is shown, add the output that proves it
        """

    @local:twins
    Scenario: two scenarios with the same steps and output are reported
      * > grep -n 'Scenario\|up' features/twins.feature
        """
        3:  Scenario: a first way
        6:      up
        9:  Scenario: a second way
        12:      up
        """




      * > eli cukes
        """
        features/twins.feature:9 same steps and output as line 3, show what is different
        """

    @local:blank
    Scenario: an empty line at the start or the end of an output is reported
      * > grep -n '^$' features/blank.feature
        """
        2:
        6:
        9:
        16:
        21:
        """


      * > eli cukes
        """
        features/blank.feature:6 empty line at the start of the output, cut it
        features/blank.feature:14 empty line at the end of the output, cut it
        """

    @local:long
    Scenario: a line over 100 characters is reported
      * > grep -n -o '^.\{30\}' features/long.feature
        """
        6:      pr/size wip has 101 file
        """
      * > eli cukes
        """
        features/long.feature:6 line 101 > 100, write a shorter one
        """

    @local:order
    Scenario: two findings in one file are reported in line order
      * > grep -n 'Scenario' features/order.feature

        """
        3:  Scenario: no answer
        6:  Scenario: a long answer
        """


      * > eli cukes
        """
        features/order.feature:3 nothing is shown, add the output that proves it
        features/order.feature:9 line 101 > 100, write a shorter one
        """

    @local:order
    Scenario: a feature that is a dead link is reported and the rest is checked
      * > ln -s nope.feature features/dead.feature
      * > eli cukes
        """
        features/dead.feature cannot be read, its link is dead
        features/order.feature:3 nothing is shown, add the output that proves it
        features/order.feature:9 line 101 > 100, write a shorter one
        """

    @local:shellred
    Scenario: a step that is no shell line is reported
      * > grep -n '^ *\* >' features/call.feature
        """
        4:    * > Agent(x, model haiku)
        8:    * > diff a b
        12:    * > cp a b
        16:    * > a word nobody knows
        """

      * > eli cukes
        """
        features/call.feature:4 Agent(...) is not a command, > runs a command
        """

    @local:newstep
    Scenario: a step that is not in the DSL is reported
      * > cat features/steps.rb
        """
        When(/^> (.+)$/) do
        end
        Then(/^the output is (.+)$/) do
        end
        """
      * > eli cukes
        """
        features/steps.rb:3 ^the output is (.+)$ is a new step, type: eli dsl
        """

    @local:dsltxt
    Scenario: a step that dsl.txt has is not reported
      * > ls features
        """
        clean.feature
        dsl.txt
        steps.rb
        """
      * > eli cukes

    @local:nodsl
    Scenario: a project with no DSL step is not checked for new steps
      * > ls features
        """
        clean.feature
        steps.rb
        """
      * > eli cukes

  Rule: eli cukes needs one features folder or one existing path

    Scenario: a folder with no features is reported
      * > eli cukes
        """
        no file features, give the folder of your .feature files
        """

    Scenario: a missing path is reported
      * > eli cukes nope
        """
        no file nope, check the path
        """

    Scenario: more than one path prints the usage
      * > eli cukes a b
        """
        usage: eli cukes [PATH]
        """

  Rule: eli dsl adds a step only in a terminal

    Scenario: no terminal refuses and adds nothing
      * > eli dsl
        """
        eli dsl: only the human adds a step, in a terminal
        """
