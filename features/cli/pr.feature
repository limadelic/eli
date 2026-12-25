Feature: PR

  Rule: eli pr runs on wip, with main, wip and done only

    @repo:wip
    Scenario: a small wip is clean
      * > eli pr
        """
        """

    @repo:onmoon
    Scenario: a branch that is checked out and is not wip is reported
      * > eli pr
        """
        pr/branch is moon, use wip
        pr/branches moon is not main, wip or done
        """

    @repo:moon
    Scenario: a branch that is not main, wip or done is reported
      * > eli pr
        """
        pr/branches moon is not main, wip or done
        """

  Rule: a branch has at most 100 files and 5000 lines against main

    @repo:bigwip
    Scenario: a wip over the max with no done is reported
      * > eli pr
        """
        pr/size wip has 101 files and no done
        pr/size wip has 5050 lines and no done
        """

    @repo:bigwipdone
    Scenario: a wip over the max with a done is clean
      * > eli pr
        """
        """

    @repo:bigdone
    Scenario: a done over the max is reported
      * > eli pr
        """
        pr/size done has 101 files, max is 100
        pr/size done has 5050 lines, max is 5000
        """

  Rule: a done has more than 50 files or more than 2000 lines against main, unless it has no difference

    @repo:smalldone
    Scenario: a done under the min is reported
      * > eli pr
        """
        pr/size done has 3 files and 3 lines, min is over 50 files or over 2000 lines
        """

    @repo:evendone
    Scenario: a done with no difference from main is clean
      * > eli pr
        """
        """

  Rule: eli pr sizes against origin main when it exists

    @repo:stalemain
    Scenario: a stale local main is not the base when origin main is ahead
      * > eli pr
        """
        """

  Rule: eli pr sizes origin done when it exists

    @repo:staledone
    Scenario: a stale local done at main is not the size of origin done
      * > eli pr
        """
        pr/size done has 3 files and 3 lines, min is over 50 files or over 2000 lines
        """

    @repo:ci
    Scenario: a done only on origin is sized
      * > eli pr
        """
        pr/size done has 18 files and 225 lines, min is over 50 files or over 2000 lines
        """

  Rule: eli pr needs a main branch to size against

    @repo:nomain
    Scenario: a repo with only wip is reported
      * > eli pr
        """
        pr/main is missing
        """

  Rule: eli pr needs a git repo and a named branch

    Scenario: a folder that is not a git repo is reported
      * > eli pr
        """
        pr/repo is not a git repo
        """

    @repo:detached
    Scenario: a detached HEAD is reported
      * > eli pr
        """
        pr/branch is detached, use wip
        """

  Rule: a project names its other branches in .eli.yml

    @repo:moon
    Scenario: a branch named in branches is clean
      * > touch .eli.yml
        """
        branches: [moon]
        """
      * > eli pr
        """
        """

    @repo:moon
    Scenario: a branch not named in branches is reported
      * > touch .eli.yml
        """
        branches: [mars]
        """
      * > eli pr
        """
        pr/branches moon is not main, wip, done or mars
        """

    @repo:wip
    Scenario: a branches that is not a list is reported
      * > touch .eli.yml
        """
        branches: 5
        """
      * > eli pr
        """
        .eli.yml branches: invalid value 5
        """
