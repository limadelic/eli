@gem
Feature: Help

  Rule: eli help

    Scenario: eli help prints the usage line
      * > eli help
          """
          usage: eli global | pr | local | rules
          """
