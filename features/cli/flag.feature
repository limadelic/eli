Feature: Flag

  Rule: eli takes no flags

    Scenario Outline: a flag is refused
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli <args>
        """
        usage: eli takes no flags, use local, rules, skill or <pattern>
        """

      Examples:
        | args                     |
        | --rules local            |
        | --fix                    |
        | fork --pattern x         |
        | CLAUDE.local.md --config |
        | --bogus CLAUDE.local.md  |
        | -x CLAUDE.local.md       |

    Scenario: a file that starts with a dash is given with ./
      * > touch -x.md
        """
        ## Rules

        * moon: main lane
        """
      * > eli local ./-x.md
        """
        ./-x.md:3 bullet * > -
        """

    Scenario: a bare dash is a file name
      * > eli -
        """
        no file -
        """

    Scenario: a flag error comes before the config is read
      * > touch .eli.yml
        """
        width: [
        """
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
        """
      * > eli -x CLAUDE.local.md 2>&1 | paste -s - | grep -x "usage: eli takes no flags, use local, rules, skill or <pattern>"
        """
        usage: eli takes no flags, use local, rules, skill or <pattern>
        """
