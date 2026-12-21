Feature: Shape

  Rule: what shape a local has

    Scenario: a local with riley, todo and rules passes
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Todo

        - cukes: write the shape of a local

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        skills/CLAUDE.local.md is clean
        """

    Scenario: a local with no todo passes
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        skills/CLAUDE.local.md is clean
        """

    Scenario: a section in the wrong order is reported
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say the result first

        ## Riley

        - "Get eli local done."
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Riley" must be before "## Rules"
        """

    Scenario: an unknown section is reported
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Lanes

        - saturn: the ls branch

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Lanes" is not a section, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: rows under no section is reported
      * > touch CLAUDE.local.md
        """
        # mars

        - moon: first row
        - saturn: second row

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:3 local/shape row is under no section, use "## Riley", "## Todo" or "## Rules"
        """

  Rule: local/shape

    Scenario: a fenced heading is clean
      * > touch CLAUDE.local.md
        """
        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: say the result first

        ```
        # Lanes
        ```
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: no riley section is clean
      * > touch CLAUDE.local.md
        """
        ## Todo

        - cukes: write the shape of a local

        ## Rules

        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a title is clean
      * > touch CLAUDE.local.md
        """
        # mars

        ## Riley

        - "Get eli local done."

        ## Rules

        - kld: say the result first
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: Locals last is clean
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say the result first

        # Locals

        - moon ⑂ pluto: $HOME/.claude/skills/pluto.md
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: Locals before Rules hits
      * > touch CLAUDE.local.md
        """
        # Locals

        - moon ⑂ pluto: $HOME/.claude/skills/pluto.md

        ## Rules

        - kld: say the result first
        """
      * > eli local
        """
        CLAUDE.local.md:5 local/shape "## Rules" must be before "# Locals"
        """

    Scenario: a local with Windows line ends is checked
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say it clean

        ## Riley

        - "Get eli local done."
        """
      * > unix2dos CLAUDE.local.md
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:5 local/shape "## Riley" must be before "## Rules"
        """

    Scenario: spaces after a heading are clean
      * > touch CLAUDE.local.md
        """
        ## Rules   

        - kld: say it clean
        """
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a heading with no name hits
      * > touch CLAUDE.local.md
        """
        ## Rules

        - kld: say it clean

        ## 

        - moon: main lane
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:5 local/shape "##" is not a section, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: a heading with markup is quoted as written
      * > touch CLAUDE.local.md
        """
        ## *Todo*

        - moon: main lane
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape "## *Todo*" is not a section, use "## Riley", "## Todo" or "## Rules"
        """

    Scenario: a line separator in a heading shows as a space
      * > touch CLAUDE.local.md
        """
        ## To<U+2028>do

        - moon: main lane
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:1 local/shape "## To do" is not a section, use "## Riley", "## Todo" or "## Rules"
        """

  Rule: fenced code

    Scenario: a fence with a backtick in its info text does not hide rows
      * > touch CLAUDE.local.md
        """
        ## Rules
        ```a`b
        - one two three four: words
        ## Heading
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:3 local/keylen key has more than 3 words
        CLAUDE.local.md:4 local/shape "## Heading" is not a section
        """

    Scenario: a fence with CR-only line ends hides its rows
      * > touch CLAUDE.local.md
        """
        ## Rules
        ```
        - one two three four: words
        ## Heading
        ```
        - mars: b
        """
      * > mac CLAUDE.local.md
      * > eli CLAUDE.local.md
        """
        """

    Scenario: a fence in a list item hides no row after it
      * > touch CLAUDE.local.md
        """
        ## Rules
        - item

          ```
        - one two three four: words
          ```
        - five six seven eight: b
        """
      * > eli CLAUDE.local.md
        """
        CLAUDE.local.md:2 local/keyed must be "- <key>: <words>"
        CLAUDE.local.md:5 local/keylen key has more than 3 words
        CLAUDE.local.md:7 local/keylen key has more than 3 words
        """

  Rule: a local is read as md

    Scenario Outline: a local is read as md
      * > touch CLAUDE.local.md
        """
        <heading>

        - moon: main lane
        <row>
        """
      * > eli local
        """
        <result>
        """

      Examples:
        | case                            | heading    | row                 | result                                          |
        | a closed heading                | ## Todo ## | - mars: second lane | $HOME/.claude/skills/CLAUDE.local.md is clean   |
        | an underlined heading           | Todo\n---- | - mars: second lane | $HOME/.claude/skills/CLAUDE.local.md is clean   |
        | a row with a tab after the dash | ## Todo    | -	moon: again       | CLAUDE.local.md:4 local/dupkey repeats key moon |

    Scenario: a row with a 1 space indent is read as a row
      * > touch CLAUDE.local.md
        """
        ## Rules

        - moon: main lane
         - moon: again
        """
      * > eli local
        """
        CLAUDE.local.md:4 local/dupkey repeats key moon
        """
