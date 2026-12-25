Feature: Rules

  Rule: eli rules <kind>

    Scenario: the local rules print as plain lines
      * > eli rules local
        """
        - Each ruling is one line: "- <key>: <clean words>".
        - A key is 1 to 3 words.
        - A row in Todo or Rules has 200 characters or fewer.
        - A ruling has no date.
        - A ruling does not say "the human".
        - A ruling has no swearing.
        - A key is used one time in its section. A new ruling with the same key replaces the old line.
        - Todo has 10 rows or fewer. Rules has 50 rows or fewer.
        - A core starts with "## Locals" when it has forks. Then "## Riley", "## Todo" and "## Rules", in that order.
        - A fork starts with "## Riley". Then "## Todo" and "## Rules", in that order.
        - Each section is used one time.
        - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
        - Only an idol or core local has a role line, and it must have one (eli local role).
        - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
        """

    Scenario: eli rules core prints the local rules with no fork line
      * > eli rules core
          """
          - Each ruling is one line: "- <key>: <clean words>".
          - A key is 1 to 3 words.
          - A row in Todo or Rules has 200 characters or fewer.
          - A ruling has no date.
          - A ruling does not say "the human".
          - A ruling has no swearing.
          - A key is used one time in its section. A new ruling with the same key replaces the old line.
          - Todo has 10 rows or fewer. Rules has 50 rows or fewer.
          - A core starts with "## Locals" when it has forks. Then "## Riley", "## Todo" and "## Rules", in that order.
          - Each section is used one time.
          - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
          - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
          """

    Scenario: eli rules fork prints the shared rules and the fork line
      * > eli rules fork
          """
          - Each ruling is one line: "- <key>: <clean words>".
          - A key is 1 to 3 words.
          - A row in Todo or Rules has 200 characters or fewer.
          - A ruling has no date.
          - A ruling does not say "the human".
          - A ruling has no swearing.
          - A key is used one time in its section. A new ruling with the same key replaces the old line.
          - Todo has 10 rows or fewer. Rules has 50 rows or fewer.
          - A fork starts with "## Riley". Then "## Todo" and "## Rules", in that order.
          - Each [key] in the riley or todo needs a Plans row, and each row's file is under plans/<fork>/.
          - Each section is used one time.
          - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
          """

    Scenario: eli rules prints past a broken config
      * > touch .eli.yml
          """
          a: [unclosed
          """
      * > eli rules local
          """
          - Each ruling is one line: "- <key>: <clean words>".
          - A key is 1 to 3 words.
          - A row in Todo or Rules has 200 characters or fewer.
          - A ruling has no date.
          - A ruling does not say "the human".
          - A ruling has no swearing.
          - A key is used one time in its section. A new ruling with the same key replaces the old line.
          - Todo has 10 rows or fewer. Rules has 50 rows or fewer.
          - A core starts with "## Locals" when it has forks. Then "## Riley", "## Todo" and "## Rules", in that order.
          - A fork starts with "## Riley". Then "## Todo" and "## Rules", in that order.
          - Each section is used one time.
          - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
          - Only an idol or core local has a role line, and it must have one (eli local role).
          - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
          """

    Scenario: eli rules with no list name prints nothing
      * > eli rules
          """
          """

    Scenario: eli rules with a list name and extra words prints the list
      * > eli rules core mars moon sol
          """
          - Each ruling is one line: "- <key>: <clean words>".
          - A key is 1 to 3 words.
          - A row in Todo or Rules has 200 characters or fewer.
          - A ruling has no date.
          - A ruling does not say "the human".
          - A ruling has no swearing.
          - A key is used one time in its section. A new ruling with the same key replaces the old line.
          - Todo has 10 rows or fewer. Rules has 50 rows or fewer.
          - A core starts with "## Locals" when it has forks. Then "## Riley", "## Todo" and "## Rules", in that order.
          - Each section is used one time.
          - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
          - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
          """

    Scenario: eli rules with an unknown list name says so
      * > eli rules moon
          """
          unknown rules list moon, use core, fork or local
          """

