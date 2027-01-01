Feature: Dsl

  Rule: eli dsl adds a step only in a terminal

    Scenario: no terminal refuses and adds nothing
      * > eli dsl; echo "exit $?"
        """
        eli dsl: only the human adds a step, in a terminal
        exit 1
        """
