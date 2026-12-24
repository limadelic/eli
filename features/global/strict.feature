@gem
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

    Scenario: an unknown key in global is an error
      * > touch ~/.claude/.eli.yml
        """
        global:
          bullets:
            maxx: 9
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        .eli.yml global.bullets.maxx: unknown key
        """
      * > echo $?
        """
        2
        """

    Scenario: a max that is not a number is an error
      * > touch ~/.claude/.eli.yml
        """
        global:
          bullets:
            max: nine
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        .eli.yml global.bullets.max: wants a number
        """
      * > echo $?
        """
        2
        """

    Scenario: file cannot be set in global
      * > touch ~/.claude/.eli.yml
        """
        global:
          file: ~/x.md
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        .eli.yml global.file: unknown key
        """
      * > echo $?
        """
        2
        """

    Scenario: a global that is not a map is an error
      * > touch ~/.claude/.eli.yml
        """
        global: 5
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        .eli.yml global: wants a map
        """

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

    Scenario: an empty global is no overrides
      * > touch ~/.claude/.eli.yml
        """
        global:
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        """

    Scenario: empty regions is no regions rule
      * > touch ~/.claude/.eli.yml
        """
        global:
          regions:
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        """

    Scenario: regions that is a number is an error
      * > touch ~/.claude/.eli.yml
        """
        global:
          regions: 5
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        .eli.yml global.regions: wants a map
        """
      * > echo $?
        """
        2
        """

    Scenario: a broken .eli.yml is an error
      * > touch ~/.claude/.eli.yml
        """
        global: [unclosed
        """
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        .eli.yml: invalid yaml
        """
      * > echo $?
        """
        2
        """

    Scenario: an unreadable .eli.yml is an error
      * > touch ~/.claude/.eli.yml
        """
        global:
          bullets:
            max: 2
        """
      * > chmod 000 ~/.claude/.eli.yml
      * > touch ~/.claude/CLAUDE.md
        """
        # Sol
        """
      * > eli global
        """
        .eli.yml cannot be read
        """
      * > echo $?
        """
        2
        """
