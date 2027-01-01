Feature: Cukes

  Rule: eli cukes names the cuke lines that a person cannot read

    @local:json/json
    Scenario: a step with raw JSON is named
      * > eli cukes
        """
        features/json.feature:6 raw JSON, write the words that the user reads
        """

    @local:json/jsoncode
    Scenario: raw JSON that holds code is named as raw JSON
      * > eli cukes
        """
        features/jsoncode.feature:6 raw JSON, write the words that the user reads
        """

    @local:json/jsonlines
    Scenario: raw JSON over more lines is named
      * > eli cukes
        """
        features/jsonlines.feature:6 raw JSON, write the words that the user reads
        """

    @local:program
    Scenario: a step with program code is named
      * > eli cukes
        """
        features/program.feature:4 program code, write a command with a plain name
        """

    @local:silent
    Scenario: a scenario with no output is named
      * > eli cukes
        """
        features/silent.feature:3 nothing is shown, add the output that proves it
        """

    @local:twins
    Scenario: two scenarios with the same steps and output are named
      * > eli cukes
        """
        features/twins.feature:9 same steps and output as line 3, show what is different
        """

    @local:long
    Scenario: a line over 100 characters is named
      * > eli cukes
        """
        features/long.feature:6 line 101 > 100, write a shorter one
        """

    @local:order
    Scenario: two findings in one file are named in line order
      * > eli cukes
        """
        features/order.feature:3 nothing is shown, add the output that proves it
        features/order.feature:9 line 101 > 100, write a shorter one
        """

    @local:order
    Scenario: a feature that is a dead link is named and the rest is checked
      * > ln -s nope.feature features/dead.feature
      * > eli cukes
        """
        features/dead.feature cannot be read, its link is dead
        features/order.feature:3 nothing is shown, add the output that proves it
        features/order.feature:9 line 101 > 100, write a shorter one
        """

    @local:clean
    Scenario: a clean feature prints nothing
      * > ls features
        """
        clean.feature
        """
      * > eli cukes

    @local:shellred
    Scenario: a step that is no shell line is named
      * > eli cukes
        """
        features/call.feature:4 Agent(...) is not a command, > runs a command
        """

    @local:clean
    Scenario: a step that is not in the DSL is named
      * > printf 'When(/^> (.+)$/) do\nend\nThen(/^the output is (.+)$/) do\nend\n' > features/steps.rb
      * > printf 'Feature: x\n  Scenario: y\n' > features/x.feature
      * > printf '    * > eli\n      """\n      a\n      """\n' >> features/x.feature
      * > eli cukes
        """
        features/steps.rb:3 ^the output is (.+)$ is a new step, only the human adds one with eli dsl
        """

    @local:clean
    Scenario: a step that dsl.txt has is not named
      * > printf 'When(/^> (.+)$/) do\nend\nThen(/^the output is (.+)$/) do\nend\n' > features/steps.rb
      * > printf '^the output is (.+)$\n' > features/dsl.txt
      * > ls features
        """
        clean.feature
        dsl.txt
        steps.rb
        """
      * > eli cukes

    @local:clean
    Scenario: a project with no DSL step is not checked for new steps
      * > printf "Given('the output is') do\nend\n" > features/steps.rb
      * > ls features
        """
        clean.feature
        steps.rb
        """
      * > eli cukes

  Rule: eli cukes needs a features folder or a path that exists, and one path

    Scenario: a folder with no features is named
      * > eli cukes
        """
        no file features, give the folder of your .feature files
        """

    Scenario: a missing path is named
      * > eli cukes nope
        """
        no file nope, check the path
        """

    Scenario: more than one path prints the usage
      * > eli cukes a b
        """
        usage: eli cukes [PATH]
        """
