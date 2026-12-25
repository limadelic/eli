Feature: Unknown

  Rule: a word or file that ruby does not run gives one line on stderr and exit 1

    Scenario Outline: a word that ruby does not run is named
      * > eli <word>
        """
        eli does not run "<word>"
        """
      * > echo $?
        """
        1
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
      * > echo $?
        """
        1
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
      * > echo $?
        """
        1
        """

    Scenario: no word prints the usage on stderr
      * > eli
        """
        usage: eli global | pr | local | rules
        """
      * > echo $?
        """
        1
        """
