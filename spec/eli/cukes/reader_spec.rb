module Eli
  RSpec.describe Cukes::Reader do
    subject(:reader) { described_class.new(text.lines) }

    let(:deny_json) do
      reason = [
        'no shell in the background for a minion: ',
        'run it in the foreground, or report'
      ].join
      {
        hookSpecificOutput: {
          hookEventName: 'PreToolUse',
          permissionDecision: 'deny',
          permissionDecisionReason: reason
        }
      }.to_json
    end
    let(:bypass_json) do
      command = [
        %q|(ruby -e 'my($n,$s)=@ARGV;setpgrp(0,0);my$t=Time::HiRes::time()+$n;|,
        %q|while(Time::HiRes::time()<$t){select(undef,undef,undef,0.05);|,
        %q|exit unless kill(0,$s)}exit unless getpgrp($s)==$s;|,
        %q|print STDERR "time is up for this command, |,
        %q|take a smaller one\\n";|,
        %q|close STDERR;close STDOUT;kill "TERM",-$s;|,
        %q|select(undef,undef,undef,0.5);kill "KILL",-$s' 119 $$ &)|
      ].join + "\nls"
      {
        hookSpecificOutput: {
          hookEventName: 'PreToolUse',
          updatedInput: { command:, run_in_background: false }
        }
      }.to_json
    end

    let(:text) do
      <<~FEATURE
        Feature: A minion and its shell in the background

          @roster:stops @hook:bash_background_of_minion @jobs:new_minion
          Scenario: A minion asks for a Bash in the background and is refused
            * > dude minion
              """
              #{deny_json}
              """

          @roster:stops @hook:foreground_of_minion @jobs:new_minion
          Scenario: A minion asks for a Bash in the foreground
            * > dude minion

          @roster:stops @hook:bypass_foreground_of_minion
          Scenario: A minion in bypass mode gets its Bash wrapped with the time left
            * > dude minion
              """
              #{bypass_json}
              """
      FEATURE
    end
    let(:scenarios) { reader.scenarios }
    let(:one) { scenarios[0] }
    let(:two) { scenarios[1] }
    let(:three) { scenarios[2] }

    it 'has the three scenarios' do
      expect(scenarios.map(&:line)).to eq([4, 11, 15])
    end

    it 'names the second scenario' do
      expect(two.name).to eq('A minion asks for a Bash in the foreground')
    end

    it 'keeps the step of a scenario' do
      expect(one.steps.map(&:line)).to eq([5])
    end

    it 'reads the step text without the keyword' do
      expect(one.steps.first.text).to eq('> dude minion')
    end

    it 'knows a command step' do
      expect(one.steps.first.command?).to be(true)
    end

    it 'reads the doc string as output' do
      expect(one.steps.first.output.map(&:line)).to eq([7])
    end

    it 'reads the doc string text without indent' do
      expect(one.steps.first.output.first.text).to start_with('{"hook')
    end

    it 'has no output without a doc string' do
      expect(two.steps.first.output).to eq([])
    end

    it 'reads the last doc string' do
      expect(three.steps.first.output.map(&:line)).to eq([18])
    end

    context 'with a background, rows, examples and doc lines' do
      let(:text) do
        <<~'FEATURE'
          Feature: rules
            Background:
              Given a base
            Scenario: rows and doc
              Given a table
                | a | b |
                | c | d |
              Given a doc
                """
                Scenario: not a scenario
                | not | a row |
                """
            Scenario Outline: outline
              Given <x>
              Examples:
                | x |
                | 1 |
        FEATURE
      end
      let(:names) { scenarios.map(&:name) }
      let(:named) { ['Background', 'rows and doc', 'outline'] }
      let(:background) { scenarios[0] }
      let(:rows) { scenarios[1] }
      let(:outline) { scenarios[2] }
      let(:doc) { rows.steps[1].output.map(&:text) }

      it 'keeps the background as a scenario of its own' do
        expect(background.steps.map(&:text)).to eq(['a base'])
      end

      it 'marks the background' do
        expect(background.background).to be(true)
      end

      it('names each scenario') { expect(names).to eq(named) }

      it 'reads the rows of examples apart from the steps' do
        expect(outline.examples).to eq(['x', '1'])
      end

      it 'reads a table row without the outer pipes' do
        expect(rows.steps[0].output.map(&:text)).to eq(['a | b', 'c | d'])
      end

      it 'reads a doc line that looks like a header as text' do
        expect(doc).to eq(['Scenario: not a scenario', '| not | a row |'])
      end

      it 'does not read the rows under examples' do
        expect(outline.steps[0].output).to eq([])
      end
    end

    context 'with a doc and no step before it' do
      let(:text) do
        <<~'FEATURE'
          Feature: odd
            Scenario: doc with no step
              """
              Scenario: not a scenario
              """
        FEATURE
      end

      it('drops the doc and keeps no step') { expect(one.steps).to eq([]) }
    end

    context 'with two spaces after the keyword' do
      let(:text) { <<~'FEATURE' }
        Feature: odd
          Scenario: two
            *  > eli cukes
            When  Agent(...)
      FEATURE
      let(:texts) { scenarios.flat_map { |found| found.steps.map(&:text) } }

      it('trims the text') do
        expect(texts).to eq(['> eli cukes', 'Agent(...)'])
      end
    end

    context 'with a step before any scenario' do
      let(:text) do
        <<~'FEATURE'
          Feature: odd
            Given a step before any scenario
            Scenario: after
              Given a step in a scenario
        FEATURE
      end
      let(:texts) { scenarios.flat_map { |found| found.steps.map(&:text) } }

      it('drops the step') { expect(texts).to eq(['a step in a scenario']) }
    end

    context 'with a table row before any step and scenario' do
      let(:text) do
        <<~'FEATURE'
          Feature: odd
            | a | b |
            Scenario: after
              Given a step
        FEATURE
      end

      it('drops the row') { expect(one.examples).to eq([]) }
    end

    context 'with two examples blocks and an escaped pipe' do
      let(:text) do
        <<~'FEATURE'
          Feature: Tables
            Scenario Outline: a row
              * > <call>
              Examples:
                | call | note |
                | Agent(x) | a \| b |
              Examples:
                | call |
                | dude otter off |
        FEATURE
      end

      let(:tables) { reader.scenarios.first.tables.map { |t| t.map(&:text) } }
      let(:want) do
        [
          [['call', 'note'], ['Agent(x)', 'a | b']],
          [['call'], ['dude otter off']]
        ]
      end

      it 'reads each block with its header and its own lines' do
        expect(tables).to eq(want)
      end

      it 'gives each row its line' do
        expect(reader.scenarios.first.tables.first.map(&:line)).to eq([5, 6])
      end
    end
  end
end
