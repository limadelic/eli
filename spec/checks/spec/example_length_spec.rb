require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/spec/example_length'

module RuboCop
  module Cop
    module Eli
      describe ExampleLength do
        include Spots

        let(:cop_config) { { 'Max' => 5, 'Warn' => 1 } }
        let(:config) { Config.new('Eli/ExampleLength' => cop_config) }
        let(:cop) { described_class.new(config) }
        let(:comments) do
          "it 'mars' do\n  mars = 1\n\n  # moon\n  mars = 2\nend"
        end

        def found(source)
          inspect_source(source).map { |o| [o.message, o.severity.name] }
        end

        def block(count, name = 'it')
          body = Array.new(count, 'mars = 1')
          ["#{name} 'mars' do", *body, 'end'].join("\n")
        end

        def error(count)
          ["Example has #{count} lines; the limit is 5.", :error]
        end

        def info(count)
          ["Example has #{count} lines; more than 1 is rare.", :info]
        end

        it 'accepts an example of 1 line' do
          expect(found(block(1))).to eq([])
        end

        it 'gives an info on 2 lines' do
          expect(found(block(2))).to eq([info(2)])
        end

        it 'gives an info on 5 lines' do
          expect(found(block(5))).to eq([info(5)])
        end

        it 'gives an error on 6 lines' do
          expect(found(block(6))).to eq([error(6)])
        end

        it 'does not count blank and comment lines' do
          expect(found(comments)).to eq([info(2)])
        end

        it 'accepts a one-line example' do
          expect(found('it { }')).to eq([])
        end

        it 'skips a before block of 6 lines' do
          expect(found(block(6, 'before'))).to eq([])
        end

        it 'checks a specify of 6 lines' do
          expect(found(block(6, 'specify'))).to eq([error(6)])
        end

        it 'checks an example of 6 lines' do
          expect(found(block(6, 'example'))).to eq([error(6)])
        end

        {
          'holds the place of an error' => [6, [[2, 0, 12]]],
          'holds the place of an info' => [2, [[2, 0, 12]]]
        }.each do |name, (count, spot)|
          it(name) { expect(spots("x = 1\n#{block(count)}")).to eq(spot) }
        end
      end
    end
  end
end
