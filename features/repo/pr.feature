Feature: PR

  PR checks the size and the name of a branch, such as wip or done, before you open a pull request to main. It also reports a file that is moved and edited in the same one.

  Rule: a clean repo with main and a small wip is silent

    @repo:clean
    Scenario: a repo with main and a small wip is silent
      * > git branch
        """
          main
        * wip
        """
      * > eli pr

  Rule: a branch has at most 100 files and 5000 lines against main

    @repo:bigwip
    Scenario: a wip over the limit with no done is reported
      * > git diff --shortstat main
        """
         101 files changed, 5050 insertions(+)
        """
      * > eli pr
        """
        pr/size wip has 101 files and no done
        pr/size wip has 5050 lines and no done
        """

    @repo:sol
    Scenario: a tag named main is not the base, the branch main is
      * > git tag
        """
        main
        """
      * > eli pr
        """
        pr/size wip has 101 files and no done
        pr/size wip has 5050 lines and no done
        """

    @repo:bigdone
    Scenario: a done over the limit is reported
      * > git diff --shortstat main done
        """
         101 files changed, 5050 insertions(+)
        """
      * > eli pr
        """
        pr/size done has 101 files, max is 100
        pr/size done has 5050 lines, max is 5000
        """

  Rule: a done not over 50 files or 2000 lines is reported

    @repo:smalldone
    Scenario: a done under the min is reported
      * > git diff --shortstat main done
        """
         3 files changed, 3 insertions(+)
        """
      * > eli pr
        """
        pr/size done has 3 files and 3 lines, min is over 50 files or over 2000 lines
        """

  Rule: eli pr sizes origin done when it exists

    @repo:ci
    Scenario: a done only on origin is sized
      * > git branch -r
        """
          origin/done
          origin/main
        """

      * > eli pr
        """
        pr/size done has 18 files and 225 lines, min is over 50 files or over 2000 lines
        """

    @repo:staledone
    Scenario: a stale local done at main is not the size of origin done
      * > git diff --stat done origin/done
        """
         done/0.md | 1 +
         done/1.md | 1 +
         done/2.md | 1 +
         3 files changed, 3 insertions(+)
        """
      * > eli pr
        """
        pr/size done has 3 files and 3 lines, min is over 50 files or over 2000 lines
        """

  Rule: a project names its other branches in .eli.yml

    @repo:moonmars
    Scenario: a branch not named in branches is reported
      * > cat .eli.yml
        """
        branches: [mars]
        """
      * > eli pr
        """
        pr/branches moon is not main, wip, done or mars
        """

    @local:badbranches
    Scenario: a `branches` key that is not a list is reported
      * > eli pr
        """
        .eli.yml branches: invalid value "moon"
        """

  Rule: the move and the edit go in different PRs

    @repo:moved
    Scenario: a file moved to a deeper folder and wrapped in a module is reported
      * > git log --format=%s main..
        """
        move
        """
      * > eli pr
        """
        pr/move old.rb moved to b/new.rb, put the move and the edit in different PRs
        """

    @repo:twosteps
    Scenario: a git mv committed alone, then the edit, is reported
      * > git log --format=%s main..
        """
        edit
        move
        """
      * > eli pr
        """
        pr/move old.rb moved to b/new.rb, put the move and the edit in different PRs
        """

    @repo:twoprs
    Scenario: a move already on main, then only the edit on wip, is not reported
      * > git show --stat --format=%s main
        """
        move

         old.rb => b/new.rb | 0
         1 file changed, 0 insertions(+), 0 deletions(-)
        """
      * > git diff --stat main
        """
         b/new.rb | 42 ++++++++++++++++++++++--------------------
         1 file changed, 22 insertions(+), 20 deletions(-)
        """
      * > eli pr

    @repo:gitmv
    Scenario: a plain git mv is not reported
      * > git diff --stat main
        """
         old.rb => b/new.rb | 0
         1 file changed, 0 insertions(+), 0 deletions(-)
        """
      * > eli pr

    @repo:split
    Scenario: a part taken out of a file that stays into a new file is not reported
      * > git diff --stat main
        """
         big.rb  | 10 ----------
         part.rb | 10 ++++++++++
         2 files changed, 10 insertions(+), 10 deletions(-)
        """
      * > eli pr

    @repo:newfile
    Scenario: a new file is not reported
      * > git diff --stat main
        """
         gone.rb | 12 ------------
         new.rb  | 20 ++++++++++++++++++++
         2 files changed, 20 insertions(+), 12 deletions(-)
        """
      * > eli pr

  Rule: eli pr sizes wip against origin main when it exists

    @repo:stalemain
    Scenario: a wip is sized against origin main, not the stale local main
      * > git diff --shortstat origin/main
        """
         101 files changed, 5000 insertions(+)
        """
      * > eli pr
        """
        pr/size wip has 101 files and no done
        """

  Rule: eli pr runs on wip, with main, wip and done only

    @repo:onmoon
    Scenario: a branch that is checked out and is not wip is reported
      * > git branch
        """
          main
        * moon
          wip
        """
      * > eli pr
        """
        pr/branch is moon, use wip
        pr/branches moon is not main, wip or done
        """

    @repo:moon
    Scenario: a branch that is not main, wip or done is reported
      * > git branch
        """
          done
          main
          moon
        * wip
        """
      * > eli pr
        """
        pr/branches moon is not main, wip or done
        """

  Rule: eli pr needs a git repo, a main and a named branch

    @repo:nomain
    Scenario: a repo with only wip is reported
      * > git branch
        """
        * wip
        """
      * > eli pr
        """
        pr/main is missing, fetch main first
        """

    Scenario: a folder that is not a git repo is reported
      * > ls -a
        """
        .
        ..
        """
      * > eli pr
        """
        pr/repo is not a git repo, run eli in a git repo
        """

    @repo:detached
    Scenario: a detached HEAD is reported
      * > git rev-parse --abbrev-ref HEAD
        """
        HEAD
        """

      * > eli pr
        """
        pr/branch is detached, use wip
        """
