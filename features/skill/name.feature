Feature: Name

  Rule: name is its folder name, with only a-z, 0-9 and dash

    Scenario Outline: a bad skill name fails
      * > touch .eli.yml
        """
        """
      * > touch <folder>/SKILL.md
        """
        ---
        name: <name>
        description: Fixture.
        ---
        """
      * > eli "<folder>"
        """
        <folder>/SKILL.md:2 name <finding>
        """

      Examples:
        | case | folder | name | finding |
        | not its folder name | mars | pluto | pluto is not its folder mars |
        | a capital | Mars | Mars | Mars has a character other than a-z, 0-9 and dash |
        | a space | mars sun | mars sun | mars sun has a character other than a-z, 0-9 and dash |
        | a dot | mars.sun | mars.sun | mars.sun has a character other than a-z, 0-9 and dash |
        | more than 64 characters | mars | nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn | 71 > 64 |
