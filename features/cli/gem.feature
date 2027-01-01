Feature: Gem

  Rule: the installed gem ships its files outside lib

    Scenario: the installed gem ships its bin, docs, rubocop rules and checks
      * > cd $GEM_HOME/gems/elint-* ; LC_ALL=C ls -1R bin checks CHANGELOG.md README.md rubocop.yml
        """
        CHANGELOG.md
        README.md
        rubocop.yml

        bin:
        eli

        checks:
        colons.rb
        folder
        method_name.rb
        one_class_per_file.rb
        port
        reach.rb
        spec
        step_list.rb
        trivial_new.rb

        checks/folder:
        count.rb
        few_files.rb
        file_prefix.rb
        files_per_folder.rb
        folders_per_folder.rb

        checks/port:
        adapters.rb
        chain.rb
        expand.rb
        port.rb
        ports
        ports.rb
        row.rb
        taken.rb
        test_use.rb

        checks/port/ports:
        clock.rb
        commands.rb
        disk.rb
        env.rb
        home.rb
        network.rb
        processes.rb
        random.rb
        terminal.rb

        checks/spec:
        example_length.rb
        expect_to.rb
        hand_stub.rb
        real_object.rb
        spec_setup.rb
        stub_target.rb
        unit_spec.rb
        """
