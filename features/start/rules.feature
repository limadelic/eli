Feature: Rules

  Rules prints the rules for a CLAUDE.local.md: `core` for the first one of an agent, `fork` for one of its forks, `local` for either kind. You see them before you write the file.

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
        - A key is used one time in its section. A new ruling with that key replaces the old one.
        - Locals, Todo, Plans and Cards have 10 rows or fewer. Rules has 50 rows or fewer.
        - A core: "## Locals" for its forks, then "## Riley", "## Todo" and "## Rules".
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
        - A row in Todo or Plans or Cards or Rules has 200 characters or fewer.
        - A ruling has no date.
        - A ruling does not say "the human".
        - A ruling has no swearing.
        - A key is used one time in its section. A new ruling with that key replaces the old one.
        - Todo, Plans and Cards have 10 rows or fewer. Rules has 50 rows or fewer.
        - A fork: "## Riley", then "## Todo" and "## Rules".
        - Each [key] in riley or todo has a Plans row: a file in plans/<fork>/ or ~/.claude/plans/.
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
        - A key is used one time in its section. A new ruling with that key replaces the old one.
        - Locals, Todo, Plans and Cards have 10 rows or fewer. Rules has 50 rows or fewer.
        - A core: "## Locals" for its forks, then "## Riley", "## Todo" and "## Rules".
        - A fork: "## Riley", then "## Todo" and "## Rules".
        - Each section is used one time.
        - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
        - Only an idol or core local has a role line, and it must have one (eli local role).
        - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
        """

    Scenario: a rules with no list name gives the list names
      * > eli rules
        """
        give a rules list, core, fork or local
        """

    Scenario: an unknown list is reported
      * > eli rules moon
        """
        unknown rules list moon, use core, fork or local
        """
