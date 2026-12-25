@todo
Feature: Frontmatter

  Rule: frontmatter is checked on every file

    Scenario: frontmatter that does not parse fails, and the next file is still checked
      * > touch mars/SKILL.md
        """
        ---
        name: [mars
        description: Fixture.
        ---
        """
      * > touch moon/SKILL.md
        """
        ---
        description: Fixture.
        ---
        """
      * > touch pluto/SKILL.md
        """
        ---
        name: *mars
        description: Fixture.
        ---
        """
      * > eli mars moon pluto
        """
        mars/SKILL.md:1 frontmatter does not parse
        moon/SKILL.md:1 name missing
        pluto/SKILL.md:1 frontmatter does not parse
        """

    Scenario: a frontmatter alias bomb does not crash
      * > touch moon/SKILL.md
        """
        ---
        a: &a [x, x, x, x, x, x, x, x, x, x]
        b: &b [*a, *a, *a, *a, *a, *a, *a, *a, *a, *a]
        c: &c [*b, *b, *b, *b, *b, *b, *b, *b, *b, *b]
        name: *c
        description: Fixture.
        ---
        """
      * > eli moon 2>&1 | paste -s - | grep -x "moon/SKILL.md:5 name is not a string"
        """
        moon/SKILL.md:5 name is not a string
        """

    Scenario: a map name is not a string
      * > touch moon/SKILL.md
        """
        ---
        name:
          first: moon
        description: Fixture.
        ---
        """
      * > eli moon 2>&1 | paste -s - | grep -x "moon/SKILL.md:2 name is not a string"
        """
        moon/SKILL.md:2 name is not a string
        """

    Scenario: a list description is not a string
      * > touch moon/SKILL.md
        """
        ---
        name: moon
        description: [mars, pluto]
        ---
        """
      * > eli moon 2>&1 | paste -s - | grep -x "moon/SKILL.md:3 description is not a string"
        """
        moon/SKILL.md:3 description is not a string
        """

    Scenario: an alias bomb description is not a string
      * > touch moon/SKILL.md
        """
        ---
        a: &a [x, x, x, x, x, x, x, x, x, x]
        b: &b [*a, *a, *a, *a, *a, *a, *a, *a, *a, *a]
        c: &c [*b, *b, *b, *b, *b, *b, *b, *b, *b, *b]
        name: moon
        description: *c
        ---
        """
      * > eli moon 2>&1 | paste -s - | grep -x "moon/SKILL.md:6 description is not a string"
        """
        moon/SKILL.md:6 description is not a string
        """

    Scenario: a quoted name key keeps its line
      * > touch moon/SKILL.md
        """
        ---
        description: Fixture.
        "name": {}
        ---
        """
      * > eli moon 2>&1 | paste -s - | grep -x "moon/SKILL.md:3 name is not a string"
        """
        moon/SKILL.md:3 name is not a string
        """

    Scenario: a spaced description key keeps its line
      * > touch moon/SKILL.md
        """
        ---
        name: moon
        description : [mars]
        ---
        """
      * > eli moon 2>&1 | paste -s - | grep -x "moon/SKILL.md:3 description is not a string"
        """
        moon/SKILL.md:3 description is not a string
        """

    Scenario: a long description with a quoted key keeps its line
      * > touch moon/SKILL.md
        """
        ---
        name: moon
        "description": dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd
        ---
        """
      * > eli moon 2>&1 | paste -s - | grep -x "moon/SKILL.md:3 description 1100 > 1024"
        """
        moon/SKILL.md:3 description 1100 > 1024
        """

    Scenario: frontmatter with windows line ends is read
      * > touch moon/SKILL.md
        """
        ---
        name: moon
        description: Fixture.
        ---
        """
      * > unix2dos moon/SKILL.md
      * > eli moon
        """
        """

    Scenario: a file with a byte order mark is read
      * > touch sun/SKILL.md
        """
        ---
        name: sun
        ---
        ## Steps

        * one
        * two
        """
      * > bom sun/SKILL.md
      * > eli sun
        """
        sun/SKILL.md:1 description missing
        sun/SKILL.md:6 bullet * > -
        sun/SKILL.md:7 bullet * > -
        """
