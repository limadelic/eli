Feature: Rules

  Rule: --rules

    Scenario: the local rules print as plain lines
      * > eli --rules local
        """
        - Each ruling is one line: "- <key>: <clean words>".
        - A key is 1 to 3 words.
        - A ruling has no date.
        - A ruling does not say "the human".
        - A ruling has no swearing.
        - A key is used one time. A new ruling with the same key replaces the old line.
        - The file has 40 lines or fewer.
        - The Riley section is the last section.
        - Each "# Locals" row is "- <fork name>: <absolute path to an .md>".
        """

    Scenario: the local rules print past a broken config
      * > touch .eli.yml
        """
        a: [unclosed
        """
      * > eli --rules local
        """
        - Each ruling is one line: "- <key>: <clean words>".
        - A key is 1 to 3 words.
        - A ruling has no date.
        - A ruling does not say "the human".
        - A ruling has no swearing.
        - A key is used one time. A new ruling with the same key replaces the old line.
        - The file has 40 lines or fewer.
        - The Riley section is the last section.
        - Each "# Locals" row is "- <fork name>: <absolute path to an .md>".
        """

    Scenario: the local rules take no files
      * > eli --rules local x.md
        """
        usage: --rules takes no files
        """

    Scenario: an unknown rules profile is a usage error
      * > eli --rules nope short/SKILL.md
        """
        usage: unknown rules profile "nope", use local
        """
