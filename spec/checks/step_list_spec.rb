require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../checks/step_list'

module RuboCop
  module Cop
    module Eli
      describe StepList do
        include Spots

        let(:home) { 'features/support/eli_steps.rb' }
        let(:file) { home }

        let(:unlisted) do
          'Step %s is not in the list; only the list in .rubocop.yml counts.'
        end
        let(:unlit) do
          'Step pattern is not a literal; only the list in .rubocop.yml counts.'
        end
        let(:twice) { 'Step %s is defined twice in this file.' }

        let(:cop_config) do
          {
            'File' => home,
            'Steps' => [
              { 'keyword' => 'When', 'pattern' => '^> (.+)$' },
              { 'keyword' => 'Given', 'pattern' => '^I am (.+)$' }
            ]
          }
        end
        let(:config) { Config.new('Eli/StepList' => cop_config) }
        let(:cop) { described_class.new(config) }

        subject(:messages) { inspect_source(source, file).map(&:message) }

        context 'with a listed step in its file' do
          let(:source) { 'When(/^> (.+)$/) { }' }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a listed Given step in its file' do
          let(:source) { 'Given(/^I am (.+)$/) { }' }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a listed step in another file' do
          let(:file) { 'spec/x_spec.rb' }
          let(:source) { 'When(/^> (.+)$/) { }' }

          it('flags it') do
            expect(messages).to eq([format(unlisted, '^> (.+)$')])
          end
        end

        context 'with a listed step in lib' do
          let(:file) { 'lib/x.rb' }
          let(:source) { 'Given(/^I am (.+)$/) { }' }

          it('flags it') do
            expect(messages).to eq([format(unlisted, '^I am (.+)$')])
          end
        end

        context 'with the slash step' do
          let(:source) { 'When(%r{^/(.+)$}) { }' }

          it('flags it') do
            expect(messages).to eq([format(unlisted, '^/(.+)$')])
          end
        end

        context 'with a listed pattern under Then' do
          let(:source) { 'Then(/^> (.+)$/) { }' }

          it('flags it') do
            expect(messages).to eq([format(unlisted, '^> (.+)$')])
          end
        end

        context 'with a string pattern that is not listed' do
          let(:source) { "Given('I am moon') { }" }

          it('flags it') do
            expect(messages).to eq([format(unlisted, 'I am moon')])
          end
        end

        context 'with a pattern made in a loop' do
          let(:source) { '%w[a b].each { |s| Given(s) { } }' }

          it('flags it') { expect(messages).to eq([unlit]) }
        end

        context 'with an interpolated pattern' do
          let(:source) { 'Given("I am #{x}") { }' }

          it('flags it') { expect(messages).to eq([unlit]) }
        end

        context 'with no pattern' do
          let(:source) { 'Given { }' }

          it('flags it') { expect(messages).to eq([unlit]) }
        end

        context 'with an interpolated regex' do
          let(:source) { 'Given(/^I am #{x}$/) { }' }

          it('flags it') { expect(messages).to eq([unlit]) }
        end

        context 'with a pattern twice in the file' do
          let(:source) { "When(/^> (.+)$/) { }\nWhen(/^> (.+)$/) { }" }

          it('flags it') { expect(messages).to eq([format(twice, '^> (.+)$')]) }
        end

        context 'with a regex slash escape and a %r slash' do
          let(:source) { "When(/^\\/(.+)$/) { }\nWhen(%r{^/(.+)$}) { }" }
          let(:expected) do
            [format(unlisted, '^/(.+)$'), format(twice, '^/(.+)$')]
          end

          it('counts it as plain text') { expect(messages).to eq(expected) }
        end

        context 'with a slash pattern in the list' do
          let(:cop_config) do
            {
              'File' => home,
              'Steps' => [{ 'keyword' => 'When', 'pattern' => '^/(.+)$' }]
            }
          end

          context 'with a regex slash escape' do
            let(:source) { 'When(/^\/(.+)$/) { }' }

            it('accepts it') { expect(messages).to eq([]) }
          end

          context 'with a %r slash' do
            let(:source) { 'When(%r{^/(.+)$}) { }' }

            it('accepts it') { expect(messages).to eq([]) }
          end

          context 'with a string slash escape' do
            let(:source) { "When('^\\/(.+)$') { }" }

            it('accepts it') { expect(messages).to eq([]) }
          end
        end

        context 'with an escaped slash in the list' do
          let(:cop_config) do
            {
              'File' => home,
              'Steps' => [{ 'keyword' => 'When', 'pattern' => '^\/(.+)$' }]
            }
          end
          let(:source) { 'When(%r{^/(.+)$}) { }' }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a listed Given step through the Cucumber DSL' do
          let(:source) { 'Cucumber::Glue::Dsl.Given(/^I am (.+)$/) { }' }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a Given on another receiver' do
          let(:source) { "other.Given('I am moon') { }" }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with an unknown When step through the Cucumber DSL' do
          let(:source) { 'Cucumber::Glue::Dsl.When(%r{^/(.+)$}) { }' }

          it('flags it') do
            expect(messages).to eq([format(unlisted, '^/(.+)$')])
          end
        end

        context 'with hooks and parameter types' do
          let(:source) do
            <<~RUBY
              Before { }
              After { }
              Around { |_s, block| block.call }
              ParameterType(name: 'x', regexp: /x/) { |x| x }
              World(Module.new)
            RUBY
          end

          it('passes it') { expect(messages).to eq([]) }
        end

        {
          'holds the place of a step with no pattern' =>
            ["x = 1\nGiven { }", [[2, 0, 5]]],
          'holds the place of an unlisted step' =>
            ["x = 1\nWhen('mars') { }", [[2, 0, 12]]]
        }.each do |name, (source, spot)|
          it(name) { expect(spots(source, file)).to eq(spot) }
        end
      end
    end
  end
end
