Feature: Rules

  Rule: --rules

    Scenario: the local rules print as plain lines
      * > eli --rules local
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
        """

    Scenario: the local rules print past a broken config
      * > touch .eli.yml
        """
        a: [unclosed
        """
      * > eli --rules local
        """
        - A key is 1 to 3 words.
        """

  Rule: eli rules <kind>

    Scenario: eli rules local is the same as --rules local
      * > eli rules local > words.txt; eli --rules local | cmp words.txt - && echo same
          """
          same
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
          """
      * > eli rules core | wc -l
          """
          11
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
          - Each section is used one time.
          """
      * > eli rules fork | wc -l
          """
          10
          """

    Scenario: eli rules prints past a broken config
      * > touch .eli.yml
          """
          a: [unclosed
          """
      * > eli rules local
          """
          - A key is 1 to 3 words.
          """

    Scenario: eli rules takes no files
      * > eli rules local x.md
          """
          usage: rules takes no files
          """

    Scenario: an unknown rules kind is a usage error
      * > eli rules nope
          """
          usage: unknown rules kind "nope", use core, fork or local
          """

    Scenario: eli rules needs a kind
      * > eli rules
          """
          usage: rules needs a kind, use core, fork or local
          """
