Feature: PR

  Rule: eli pr runs on wip, with main, wip and done only

    Scenario Outline: a wip under the cap is clean
      * > repo main
      * > branch wip adds <size>
      * > checkout wip
      * > eli pr
        """
        """

      Examples:
        | size       |
        | 99 files   |
        | 4999 lines |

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
      * > branch done adds 3 files
      * > branch moon adds 3 files
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        pr/branches moon is not main, wip or done
        """

  Rule: a branch has fewer than 100 files and fewer than 5000 lines against main

    Scenario Outline: a wip over the cap with no done is reported
      * > repo main
      * > branch wip adds <size>
      * > checkout wip
      * > eli pr
        """
        pr/size wip has <size> and no done
        """

      Examples:
        | size       |
        | 100 files  |
        | 5000 lines |

    Scenario: a wip over both caps with no done reports both
      * > repo main
      * > branch wip adds 100 files of 50 lines each
      * > checkout wip
      * > eli pr
        """
        pr/size wip has 100 files and no done
        pr/size wip has 5000 lines and no done
        """

    Scenario: a wip over the cap with a done is clean
      * > repo main
      * > branch done adds 3 files
      * > branch wip adds 100 files
      * > checkout wip
      * > eli pr
        """
        """

    Scenario Outline: a done over the cap is reported
      * > repo main
      * > branch done adds <size>
      * > branch wip adds 3 files
      * > checkout wip
      * > eli pr
        """
        pr/size done has <size>
        """

      Examples:
        | size       |
        | 100 files  |
        | 5000 lines |

  Rule: eli pr sizes against origin main when it exists

    Scenario: a stale local main is not the base when origin main is ahead
      * > repo main
      * > remote ahead by 60 files
      * > branch wip adds 60 files on origin main
      * > checkout wip
      * > eli pr
        """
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

    Scenario: a word after pr is a usage error
      * > repo main
      * > eli pr extra
        """
        usage: pr takes no words
        """
