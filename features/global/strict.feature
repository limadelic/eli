Feature: Global strict

  Rule: a global key in the .eli.yml of the global folder sets the regions and limits

    Scenario: an unlisted heading fails
      * > touch ~/.claude/.eli.yml
        """
        global:
          regions:
            Mars: { required: true }
            Moon:
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Mars
        # Sol
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Sol is not a region
        """

    Scenario: a missing required region fails
      * > touch ~/.claude/.eli.yml
        """
        global:
          regions:
            Mars: { required: true }
            Moon:
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Moon
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:1 Mars is missing
        """

    Scenario: a region with its own max fails on its 3rd bullet
      * > touch ~/.claude/.eli.yml
        """
        global:
          regions:
            Moon:
              bullets: { max: 2 }
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Moon
        - a
        - b
        - c
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:4 Moon bullets 3 > 2
        """

    Scenario: a region name in other capitals is listed
      * > touch ~/.claude/.eli.yml
        """
        global:
          regions:
            Mars: { required: true }
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # MARS
        """
      * > eli global
        """
        """

    Scenario: an override of max changes only max
      * > touch ~/.claude/.eli.yml
        """
        global:
          bullets:
            max: 2
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        - a
        - b
        - c
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:4 Sol bullets 3 > 2
        """

    Scenario: an override of max keeps the mark
      * > touch ~/.claude/.eli.yml
        """
        global:
          bullets:
            max: 2
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        * a
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:2 Sol mark * is not -
        """

    Scenario: the cwd does not change the file that is read
      * > touch ~/.claude/.eli.yml
        """
        global:
          bullets:
            max: 2
        """
      * > touch ~/work/notes.md
        """
        x
        """
      * > cd ~/work
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        - a
        - b
        - c
        """
      * > eli global
        """
        ~/.claude/CLAUDE.md:4 Sol bullets 3 > 2
        """

    Scenario: branches and other keys of the file do not matter to global
      * > touch ~/.claude/.eli.yml
        """
        branches: [mars]
        global:
          bullets:
            max: 2
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        - a
        """
      * > eli global
        """
        """

    Scenario Outline: a bad global value is an error
      * > touch ~/.claude/.eli.yml
        """
        <config>
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        <report>
        """

      Examples:
        | config                             | report                                      |
        | global:\n  bullets:\n    maxx: 9     | .eli.yml global.bullets.maxx: unknown key   |
        | global:\n  bullets:\n    max: nine   | .eli.yml global.bullets.max: wants a number |
        | global:\n  file: ~/x.md             | .eli.yml global.file: unknown key           |
        | global: 5                          | .eli.yml global: wants a map                |
        | global:\n  regions: 5              | .eli.yml global.regions: wants a map        |

    Scenario: a region named by a number or a true is text
      * > touch ~/.claude/.eli.yml
        """
        global:
          regions:
            1:
            true:
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # 1
        # true
        """
      * > eli global
        """
        """

    Scenario Outline: an empty value changes nothing
      * > touch ~/.claude/.eli.yml
        """
        <config>
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        """

      Examples:
        | config              |
        | global:             |
        | global:\n  regions: |
