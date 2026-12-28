Feature: Gem

  Rule: the installed gem ships its files outside lib

    Scenario: the installed gem ships its bin, docs, rubocop rules and cops
      * > gem contents elint --no-prefix | grep -v '^lib/'
        """
        CHANGELOG.md
        README.md
        bin/eli
        cops/chain.rb
        cops/colons.rb
        cops/example_length.rb
        cops/expect_to.rb
        cops/few_files.rb
        cops/file_prefix.rb
        cops/files_per_folder.rb
        cops/folder_files.rb
        cops/hand_stub.rb
        cops/method_name.rb
        cops/one_class_per_file.rb
        cops/port.rb
        cops/ports.rb
        cops/real_object.rb
        cops/spec_setup.rb
        cops/step_list.rb
        cops/stub_target.rb
        cops/taken.rb
        cops/test_use.rb
        cops/unit_spec.rb
        rubocop.yml
        """
