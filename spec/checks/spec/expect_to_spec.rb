require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/spec/expect_to'

module RuboCop
  module Cop
    module Eli
      describe ExpectTo do
        let(:cop_config) { { 'Max' => 80 } }
        let(:config) { Config.new('Eli/ExpectTo' => cop_config) }
        let(:cop) { described_class.new(config) }
        let(:call_text) do
          'lines_of(folder_one_more_time, folder_two_more_time_here_now)'
        end
        let(:long) do
          "expect(lines_of(folder_one_more_time)).to " \
            "eq([says(folder, 'a long text line here')])"
        end
        let(:over) do
          'Expect statement is over %d characters; .to must start its own line.'
        end

        subject(:offenses) { inspect_source(source) }
        subject(:messages) { offenses.map(&:message) }

        context 'with a statement that fits on one line' do
          let(:source) { 'expect(x).to eq(1)' }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a long one line statement' do
          let(:source) { long }

          it('flags it') { expect(messages).to eq([format(over, 80)]) }
          it('reports at the expect') do
            expect(offenses.map(&:column)).to eq([0])
          end
        end

        context 'with a long one line statement on line 2' do
          let(:source) { "x = 1\n#{long}" }
          let(:spot) do
            offenses.map { |o| [o.line, o.column, o.column_length] }
          end

          it('holds the place') { expect(spot).to eq([[2, 0, long.length]]) }
        end

        context 'with a long statement with .to first on its line' do
          let(:source) do
            "expect(lines_of(folder_one_more_time))\n" \
              "  .to eq([says(folder, 'a long text line here')])"
          end

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a long statement with .to after a broken line' do
          let(:source) do
            "expect(lines_of(folder_one_more_time)).to eq(\n" \
              "  [says(folder, 'a long text line here')]\n" \
              ')'
          end

          it('flags it') { expect(messages).to eq([format(over, 80)]) }
        end

        context 'with a broken statement that fits on one line' do
          let(:source) { "expect(\n  x\n).to eq(2)" }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a broken expect and .to after it' do
          let(:source) do
            "expect(\n  lines_of(folder_one_more_time)\n" \
              ").to eq([says(folder, 'a long text line here')])"
          end

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with not_to' do
          let(:source) { long.sub('.to ', '.not_to ') }

          it('flags it') { expect(messages).to eq([format(over, 80)]) }
        end

        context 'with to_not' do
          let(:source) { long.sub('.to ', '.to_not ') }

          it('flags it') { expect(messages).to eq([format(over, 80)]) }
        end

        context 'with a long one line block expect' do
          let(:source) do
            'expect { lines_of(folder_one_more_time)' \
              '.fetch(say_it_longer_than_before) }.to raise_error'
          end

          it('flags it') { expect(messages).to eq([format(over, 80)]) }
        end

        context 'with a multi line do block' do
          let(:source) do
            "expect do\n" \
              "  lines_of(folder_one_more_time)\n" \
              "    .fetch(say_it_longer_than_before)\n" \
              'end.to raise_error'
          end

          it('skips it') { expect(messages).to eq([]) }
        end

        context 'with a multi line block in the matcher' do
          let(:source) do
            "expect(x).to eq(lines_of(folder_one_more_time).map do |one|\n" \
              "  one.fetch(say_it_longer_than_before)\n" \
              'end)'
          end

          it('skips it') { expect(messages).to eq([]) }
        end

        context 'with a heredoc argument' do
          let(:source) { "expect(#{call_text}).to eq(<<~TEXT)\n  a text\nTEXT" }

          it('skips it') { expect(messages).to eq([]) }
        end

        context 'with a bare to call' do
          let(:source) { "to(#{call_text})" }

          it('ignores it') { expect(messages).to eq([]) }
        end

        context 'with a long statement that is not expect' do
          let(:source) { long.sub('expect', 'foo') }

          it('ignores it') { expect(messages).to eq([]) }
        end

        context 'with a long statement on another receiver' do
          let(:source) { long.sub('expect', 'other.expect') }

          it('ignores it') { expect(messages).to eq([]) }
        end

        context 'with a long call on expect that is not a matcher' do
          let(:source) { long.sub('.to eq', '.eq') }

          it('ignores it') { expect(messages).to eq([]) }
        end

        context 'with a line break in the arguments' do
          let(:cop_config) { { 'Max' => 21 } }
          let(:source) { "expect(x).to eq(1,\n  2)" }

          it('accepts it') { expect(messages).to eq([]) }
        end

        context 'with a smaller Max' do
          let(:cop_config) { { 'Max' => 20 } }

          context 'with a statement over Max' do
            let(:source) { 'expect(x).to eq(1234567)' }

            it('flags it') { expect(messages).to eq([format(over, 20)]) }
          end

          context 'with a statement one over Max' do
            let(:source) { 'expect(x).to eq(1234)' }

            it('flags it') { expect(messages).to eq([format(over, 20)]) }
          end

          context 'with a statement of exactly Max' do
            let(:source) { 'expect(x).to eq(123)' }

            it('accepts it') { expect(messages).to eq([]) }
          end

          context 'with the indentation' do
            let(:source) { "#{' ' * 12}expect(x).to eq(1)" }

            it('flags it') { expect(messages).to eq([format(over, 20)]) }
          end

          context 'with a line break in the arguments' do
            let(:source) { "expect(x).to eq(1,\n  2)" }

            it('flags it') { expect(messages).to eq([format(over, 20)]) }
          end

          context 'with a broken call that fits once tight' do
            let(:source) { "expect(x).to eq(\n  123\n)" }

            it('accepts it') { expect(messages).to eq([]) }
          end
        end
      end
    end
  end
end
