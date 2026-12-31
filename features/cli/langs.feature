Feature: Langs

  Rule: eli langs names a tracked line that runs perl or python

    @repo:tongues
    Scenario: a script with perl in a string and python in a heredoc names both lines
      * > eli langs
        """
        run.sh:1 perl, write it in ruby
        run.sh:2 python, write it in ruby
        """

  Rule: eli langs names no line that only names a language

    @repo:rules
    Scenario: a rule that forbids python is silent
      * > cat CLAUDE.md
        """
        - No python, use node or ruby
        """
      * > eli langs

  Rule: eli langs needs a git repo

    Scenario: a folder that is no git repo is named
      * > eli langs
        """
        not a git repo: .
        """
