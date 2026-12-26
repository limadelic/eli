@todo
Feature: Name

  Rule: an agent name has no colon, no dash at the start, and 256 characters at most

    Scenario Outline: a bad agent name fails
      * > touch agents/pluto.md
        """
        ---
        name: "<name>"
        description: Fixture.
        ---
        """
      * > eli agents
        """
        agents/pluto.md:2 name <finding>
        """

      Examples:
        | case | name | finding |
        | a colon | mars:sol | mars:sol has a colon |
        | a dash at the start | -mars | -mars starts with a dash |
        | more than 256 characters | nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn | 257 > 256 |

    Scenario: an agent name with a dot that is not its file name is clean
      * > touch agents/pluto.md
        """
        ---
        name: mars.sol
        description: Fixture.
        ---
        """
      * > eli agents
        """
        """

    Scenario: an agent name longer than 64 is clean
      * > touch agents/venus.md
        """
        ---
        name: nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn
        description: Fixture.
        ---
        """
      * > eli agents
        """
        """
