Feature: Unknown

  Rule: eli names a word that it does not run

    Scenario Outline: a word that ruby does not run is named
      * > eli <word>
        """
        eli does not run "<word>"
        """

      Examples:
        | word      |
        | agent     |
        | claude    |
        | skill     |
        | SKILL.md  |
        | ../global |

    Scenario: a folder with a SKILL.md is named
      * > touch mars/SKILL.md
        """
        """
      * > eli mars
        """
        eli does not run "mars"
        """

    Scenario: a CLAUDE.md with a SKILL.md names the SKILL.md
      * > touch CLAUDE.md
        """
        """
      * > touch SKILL.md
        """
        """
      * > eli CLAUDE.md SKILL.md
        """
        eli does not run "SKILL.md"
        """

    Scenario: no word prints the usage
      * > eli
        """
        usage: eli global | pr | local | rules
        """
