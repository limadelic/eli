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
