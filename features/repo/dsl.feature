Feature: DSL

  The DSL is the list of steps that your .feature files may use. Only a person adds a step, in a terminal.

  Rule: eli dsl adds a step only in a terminal

    Scenario: no terminal refuses and adds nothing
      * > eli dsl
        """
        eli dsl: only the human adds a step, in a terminal
        """
