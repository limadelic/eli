require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/method_name'

module RuboCop
  module Cop
    module Eli
      describe MethodName do
        include Spots

        let(:cop_config) { { 'Allowed' => [] } }
        let(:config) { Config.new('Eli/MethodName' => cop_config) }
        let(:cop) { described_class.new(config) }
        let(:none) { [] }
        let(:long_faults) { [long('pattern_faults')] }
        let(:many_check) { [many('check_each_file')] }

        def found(source)
          inspect_source(source).map { |o| [o.message, o.severity.name] }
        end

        def long(name)
          text = 'Method %s is %d characters; two words get 12.'
          [format(text, name, name.length), :warning]
        end

        def many(name)
          text = 'Method %s has %d words; the limit is 2.'
          [format(text, name, name.count('_') + 1), :error]
        end

        {
          none: [
            [
              'accepts one word at any length',
              'def verylongsinglewordname; end'
            ],
            ['accepts two words up to 12 characters', 'def bad_patterns; end'],
            [
              'does not count the underscore of _check_one',
              'def _check_one; end'
            ],
            [
              'does not count the underscore of _bad_patterns',
              'def _bad_patterns; end'
            ],
            [
              'does not count the mark of bad_patterns?',
              'def bad_patterns?; end'
            ],
            [
              'does not count the mark of bad_patterns=',
              'def bad_patterns=(value); end'
            ],
            [
              'accepts a define_method string name that is short',
              "define_method('bad_patterns') { }"
            ],
            [
              'skips a define_method name that is not a literal',
              'define_method(name) { }'
            ]
          ],
          long_faults: [
            [
              'warns on two words over 12 characters',
              'def pattern_faults; end'
            ],
            [
              'counts the name without its ending mark',
              'def pattern_faults?; end'
            ],
            ['checks an attr_reader name', 'attr_reader :pattern_faults'],
            ['checks an attr_writer name', 'attr_writer :pattern_faults'],
            ['checks a let name', 'let(:pattern_faults) { 1 }'],
            ['checks a let! name', 'let!(:pattern_faults) { 1 }'],
            ['checks a subject name', 'subject(:pattern_faults) { 1 }']
          ],
          many_check: [
            ['errors on three words', 'def check_each_file; end'],
            [
              'errors on three words in a self method',
              'def self.check_each_file; end'
            ],
            ['checks an attr_accessor name', 'attr_accessor :check_each_file'],
            [
              'checks a define_method symbol name',
              'define_method(:check_each_file) { }'
            ]
          ]
        }.each do |want, rows|
          rows.each do |name, source|
            it(name) { expect(found(source)).to eq(public_send(want)) }
          end
        end

        context 'with a name in Allowed' do
          let(:cop_config) { { 'Allowed' => ['check_each_file'] } }

          it 'accepts the allowed name' do
            expect(found('def check_each_file; end')).to eq([])
          end
        end

        {
          'holds the place of a too many def' =>
            ["x = 1\ndef check_each_file; end", [[2, 0, 24]]],
          'holds the place of a too long def' =>
            ["x = 1\ndef pattern_faults; end", [[2, 0, 23]]]
        }.each do |name, (source, spot)|
          it(name) { expect(spots(source)).to eq(spot) }
        end
      end
    end
  end
end
