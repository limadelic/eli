Feature: Gem

  Rule: the installed gem ships its files outside lib

    Scenario: the installed gem ships its bin, docs, rubocop rules and cops
      * > gem contents elint --no-prefix | grep -v '^lib/'
        """
        CHANGELOG.md
        README.md
        bin/eli
        cops/colons.rb
        cops/folder/few_files.rb
        cops/folder/file_prefix.rb
        cops/folder/files_per_folder.rb
        cops/folder/folder_files.rb
        cops/folder/folders_per_folder.rb
        cops/method_name.rb
        cops/one_class_per_file.rb
        cops/port/adapters.rb
        cops/port/chain.rb
        cops/port/expand.rb
        cops/port/port.rb
        cops/port/ports.rb
        cops/port/ports/clock.rb
        cops/port/ports/commands.rb
        cops/port/ports/disk.rb
        cops/port/ports/env.rb
        cops/port/ports/home.rb
        cops/port/ports/network.rb
        cops/port/ports/processes.rb
        cops/port/ports/random.rb
        cops/port/ports/terminal.rb
        cops/port/row.rb
        cops/port/taken.rb
        cops/port/test_use.rb
        cops/reach.rb
        cops/spec/example_length.rb
        cops/spec/expect_to.rb
        cops/spec/hand_stub.rb
        cops/spec/real_object.rb
        cops/spec/spec_setup.rb
        cops/spec/stub_target.rb
        cops/spec/unit_spec.rb
        cops/step_list.rb
        cops/trivial_new.rb
        rubocop.yml
        """

  Rule: each file of the gem requires what it uses

    Scenario: each file of the gem loads alone
      * > gem contents elint | grep 'lib/.*rb$' | xargs -n1 ruby -e 'require ARGV[0]'

    Scenario: each name that a file uses resolves when it loads alone
      * > gem contents elint | grep 'lib/.*rb$' | xargs -n1 names
