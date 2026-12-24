@gem
Feature: PR

  Rule: eli pr runs on wip, with main, wip and done only

    Scenario Outline: a wip at the max is clean
      * > repo main
      * > branch wip adds <size>
      * > checkout wip
      * > eli pr
        """
        """

      Examples:
        | size       |
        | 100 files  |
        | 5000 lines |

    Scenario: a branch that is not wip is reported
      * > repo main
      * > branch moon adds 3 files
      * > checkout moon
      * > eli pr
        """
        pr/branch is moon, use wip
        """

    Scenario: a fourth branch is reported
      * > repo main
      * > branch done adds 51 files
      * > branch moon adds 3 files
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        pr/branches moon is not main, wip or done
        """

  Rule: a branch has at most 100 files and 5000 lines against main

    Scenario Outline: a wip over the max with no done is reported
      * > repo main
      * > branch wip adds <size>
      * > checkout wip
      * > eli pr
        """
        pr/size wip has <size> and no done
        """

      Examples:
        | size       |
        | 101 files  |
        | 5001 lines |

    Scenario: a wip over both caps with no done reports both
      * > repo main
      * > branch wip adds 101 files of 50 lines each
      * > checkout wip
      * > eli pr
        """
        pr/size wip has 101 files and no done
        pr/size wip has 5050 lines and no done
        """

    Scenario: a wip over the max with a done is clean
      * > repo main
      * > branch done adds 51 files
      * > branch wip adds 101 files
      * > checkout wip
      * > eli pr
        """
        """

    Scenario Outline: a done at the max is clean
      * > repo main
      * > branch done adds <size>
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        """

      Examples:
        | size       |
        | 100 files  |
        | 5000 lines |

    Scenario Outline: a done over the max is reported
      * > repo main
      * > branch done adds <size>
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        <report>
        """

      Examples:
        | size       | report                                   |
        | 101 files  | pr/size done has 101 files, max is 100   |
        | 5001 lines | pr/size done has 5001 lines, max is 5000 |

  Rule: a done has more than 50 files or more than 2000 lines against main, unless it has no difference

    Scenario Outline: a done over the min is clean
      * > repo main
      * > branch done adds <size>
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        """

      Examples:
        | size       |
        | 51 files   |
        | 2001 lines |

    Scenario Outline: a done under the min is reported
      * > repo main
      * > branch done adds <size>
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        pr/size done has <report>, min is over 50 files or over 2000 lines
        """

      Examples:
        | size       | report                 |
        | 50 files   | 50 files and 50 lines  |
        | 2000 lines | 1 files and 2000 lines |

    Scenario: a done with no difference from main is clean
      * > repo main
      * > branch done at main
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        """

  Rule: eli pr sizes against origin main when it exists

    Scenario: a stale local main is not the base when origin main is ahead
      * > repo main
      * > remote ahead by 60 files
      * > branch wip adds 60 files on origin main
      * > checkout wip
      * > eli pr
        """
        """

  Rule: eli pr sizes origin done when it exists

    Scenario: a stale local done at main is not the size of origin done
      * > repo main
      * > branch done at main
      * > origin done adds 3 files
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        pr/size done has 3 files and 3 lines, min is over 50 files or over 2000 lines
        """

    Scenario: a local done of 3 files is not the size of origin done of 51 files
      * > repo main
      * > branch done adds 3 files
      * > origin done adds 51 files
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        """

    Scenario: a wip over the max with only origin done is clean
      * > repo main
      * > origin done adds 51 files
      * > branch wip adds 101 files
      * > checkout wip
      * > eli pr
        """
        """

    Scenario: a done of 18 files and 225 lines on origin is sized in CI
      * > repo only wip
      * > origin has main and done of 18 files and 225 lines
      * > eli pr
        """
        pr/size done has 18 files and 225 lines, min is over 50 files or over 2000 lines
        """

  Rule: eli pr needs a main branch to size against

    Scenario: a repo with only wip is reported
      * > repo only wip
      * > eli pr
        """
        pr/main is missing
        """

  Rule: eli pr needs a git repo, a named branch and no extra words

    Scenario Outline: a cwd that is not a work tree is reported
      * > repo main
      * > bare copy of main
      * > cd <where>
      * > eli pr
        """
        pr/repo is not a git repo
        """

      Examples:
        | where                     |
        | ~/.claude/skills/.git     |
        | ~/.claude/skills/bare.git |

    Scenario: a folder that is not a git repo is reported
      * > eli pr
        """
        pr/repo is not a git repo
        """

    Scenario: a PATH with node and no git is reported
      * > repo main
      * > no git
      * > eli pr
        """
        pr/repo is not a git repo
        """

    Scenario: a detached HEAD is reported
      * > repo main
      * > branch wip adds 3 files
      * > checkout wip
      * > detach
      * > eli pr
        """
        pr/branch is detached, use wip
        """

  Rule: a project names its other branches in .eli.yml

    Scenario: a branch named in branches is clean
      * > repo main
      * > branch mars adds 3 files
      * > branch wip adds 3 files
      * > checkout wip
      * > touch .eli.yml
        """
        branches: [mars]
        """
      * > eli pr
        """
        """

    Scenario: a branch not named in branches is reported
      * > repo main
      * > branch mars adds 3 files
      * > branch moon adds 3 files
      * > branch wip adds 3 files
      * > checkout wip
      * > touch .eli.yml
        """
        branches: [mars]
        """
      * > eli pr
        """
        pr/branches moon is not main, wip, done or mars
        """

    Scenario: a branches key in the parent folder of the cwd counts
      * > touch .eli.yml
        """
        branches: [mars]
        """
      * > touch proj/README.md
        """
        # Fixture
        """
      * > cd proj
      * > repo main
      * > branch mars adds 3 files
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        """

    Scenario: a branches that is not a list is reported
      * > repo main
      * > branch wip adds 3 files
      * > checkout wip
      * > touch .eli.yml
        """
        branches: 5
        """
      * > eli pr
        """
        .eli.yml branches: invalid value 5
        """

