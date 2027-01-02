Feature: Langs

  Langs reports each line in the files of a git repo that runs perl or python, to write again in ruby. You see the file, the line number and the language.

  Rule: eli langs names a tracked line that runs perl or python

    @repo:perlstring
    Scenario: a script that runs perl is reported
      * > grep -o perl run.sh
        """
        perl
        """
      * > eli langs
        """
        run.sh:1 perl, write it in ruby
        """

    @repo:heredoc
    Scenario: a heredoc that runs python is reported
      * > eli langs
        """
        run.sh:1 python, write it in ruby
        """

    @repo:twolines
    Scenario: two lines of one script are reported
      * > eli langs
        """
        run.sh:1 perl, write it in ruby
        run.sh:2 python, write it in ruby
        """

  Rule: eli langs names no line that only names a language

    @repo:rules
    Scenario: a rule that forbids python is silent
      * > ls
        """
        CLAUDE.md
        README.md
        """
      * > eli langs

  Rule: eli langs needs a git repo

    Scenario: a folder that is no git repo is reported
      * > eli langs
        """
        not a git repo: ., run eli in a git repo
        """
