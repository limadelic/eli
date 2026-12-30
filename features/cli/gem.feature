Feature: Gem

  Rule: the installed gem ships its files outside lib

    Scenario: the installed gem ships its bin, docs, rubocop rules and checks
      * > gem contents elint --no-prefix | grep -v '^lib/'
        """
        CHANGELOG.md
        README.md
        bin/eli
        checks/colons.rb
        checks/folder/count.rb
        checks/folder/few_files.rb
        checks/folder/file_prefix.rb
        checks/folder/files_per_folder.rb
        checks/folder/folders_per_folder.rb
        checks/method_name.rb
        checks/one_class_per_file.rb
        checks/port/adapters.rb
        checks/port/chain.rb
        checks/port/expand.rb
        checks/port/port.rb
        checks/port/ports.rb
        checks/port/ports/clock.rb
        checks/port/ports/commands.rb
        checks/port/ports/disk.rb
        checks/port/ports/env.rb
        checks/port/ports/home.rb
        checks/port/ports/network.rb
        checks/port/ports/processes.rb
        checks/port/ports/random.rb
        checks/port/ports/terminal.rb
        checks/port/row.rb
        checks/port/taken.rb
        checks/port/test_use.rb
        checks/reach.rb
        checks/spec/example_length.rb
        checks/spec/expect_to.rb
        checks/spec/hand_stub.rb
        checks/spec/real_object.rb
        checks/spec/spec_setup.rb
        checks/spec/stub_target.rb
        checks/spec/unit_spec.rb
        checks/step_list.rb
        checks/trivial_new.rb
        rubocop.yml
        """

  Rule: each file of the gem requires what it uses

    Scenario: each file of the gem loads alone
      * > gem contents elint | grep 'lib/.*rb$' | xargs -n1 ruby -e 'require ARGV[0]'

    Scenario: each name that a file uses resolves when it loads alone
      * > gem contents elint | grep 'lib/.*rb$' | xargs -n1 names
