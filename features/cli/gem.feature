Feature: Gem

  Rule: the installed gem ships its files outside lib

    Scenario: the installed gem ships its bin, docs, rubocop rules and checks
      * > LC_ALL=C ls $GEM_HOME/gems/elint-*
        """
        CHANGELOG.md
        README.md
        bin
        checks
        lib
        rubocop.yml
        """
      * > ls $GEM_HOME/gems/elint-*/checks
        """
        colons.rb
        folder
        method_name.rb
        one_class_per_file.rb
        port
        reach.rb
        spec
        step_list.rb
        trivial_new.rb
        """
