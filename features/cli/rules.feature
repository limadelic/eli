Feature: Rules

  Rule: eli rules prints one list of rules

    Scenario: a core gets the shared rules and the core lines
      * > eli rules core
        """
        - Each ruling is one line: "- <key>: <clean words>".
        - A line in a list section is an item.
        - A key is 1 to 3 words.
        - A row in Locals or Todo or Plans or Cards or Rules has 200 characters or fewer.
        - A ruling has no date.
        - A ruling does not say "the human".
        - A ruling has no swearing.
        - A key is used one time in its section. A new ruling with the same key replaces the old line.
        - Locals has 10 rows or fewer. Todo has 10 rows or fewer. Plans has 10 rows or fewer. Cards has 10 rows or fewer. Rules has 50 rows or fewer.
        - A core starts with "## Locals" when it has forks. Then "## Riley", "## Todo" and "## Rules", in that order.
        - Each section is used one time.
        - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
        - Only an idol or core local has a role line, and it must have one (eli local role).
        - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
        """

    Scenario: a fork gets the shared rules and the fork lines
      * > eli rules fork
        """
        - Each ruling is one line: "- <key>: <clean words>".
        - A line in a list section is an item.
        - A key is 1 to 3 words.
        - A row in Locals or Todo or Plans or Cards or Rules has 200 characters or fewer.
        - A ruling has no date.
        - A ruling does not say "the human".
        - A ruling has no swearing.
        - A key is used one time in its section. A new ruling with the same key replaces the old line.
        - Locals has 10 rows or fewer. Todo has 10 rows or fewer. Plans has 10 rows or fewer. Cards has 10 rows or fewer. Rules has 50 rows or fewer.
        - A fork starts with "## Riley". Then "## Todo" and "## Rules", in that order.
        - Each [key] in the riley or todo needs a Plans row, and each row's file is under plans/<fork>/.
        - Each section is used one time.
        - Only an idol or core local has a role line, and it must have one (eli local role).
        - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
        """

    @local:badyml
    Scenario: a local gets its rules past a config that does not parse
      * > eli rules local
        """
        - Each ruling is one line: "- <key>: <clean words>".
        - A line in a list section is an item.
        - A key is 1 to 3 words.
        - A row in Locals or Todo or Plans or Cards or Rules has 200 characters or fewer.
        - A ruling has no date.
        - A ruling does not say "the human".
        - A ruling has no swearing.
        - A key is used one time in its section. A new ruling with the same key replaces the old line.
        - Locals has 10 rows or fewer. Todo has 10 rows or fewer. Plans has 10 rows or fewer. Cards has 10 rows or fewer. Rules has 50 rows or fewer.
        - A core starts with "## Locals" when it has forks. Then "## Riley", "## Todo" and "## Rules", in that order.
        - A fork starts with "## Riley". Then "## Todo" and "## Rules", in that order.
        - Each section is used one time.
        - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
        - Only an idol or core local has a role line, and it must have one (eli local role).
        - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
        """

    Scenario: an unknown list is named
      * > eli rules moon
        """
        unknown rules list moon, use core, fork or local
        """
