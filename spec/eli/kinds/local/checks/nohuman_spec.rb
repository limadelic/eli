module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Nohuman do
          subject(:check) { described_class.new(nil) }

          let(:want) { [] }

          def row(line, whole)
            item = Object.new
            { line:, whole:, owner: '## Rules', ruled?: true }
              .each { |name, value| stub(item, name).returns(value) }
            item
          end

          def found(*rows)
            check.hits(rows).map { |hit| [hit.line, hit.id, hit.text] }
          end

          def flag(line)
            [line, 'local/nohuman', 'names the human, cut the name']
          end

          context 'with rows that do not name the human' do
            let(:humane) { row(2, '- moon: the humane way') }
            let(:humans) { row(3, '- saturn: humans first') }

            it('leaves them') { expect(found(humane, humans)).to eq(want) }
          end

          context 'with the human glued to a word' do
            let(:glued) { row(2, '- moon: nothe human') }

            it('leaves it') { expect(found(glued)).to eq(want) }
          end

          context 'with the human in capitals' do
            let(:capitals) { row(3, '- moon: The Human asked') }
            let(:want) { [flag(3)] }

            it('flags it at its line') { expect(found(capitals)).to eq(want) }
          end

          context 'with the human in lowercase' do
            let(:lower) { row(2, '- mars: the human') }
            let(:want) { [flag(2)] }

            it('flags it at its line') { expect(found(lower)).to eq(want) }
          end

          context 'with a name in the key of a dated ruling' do
            let(:dated) { row(3, '- Dec 21 2025, the human: keep it') }

            it('leaves it') { expect(found(dated)).to eq(want) }
          end

          context 'with a name in the words of a dated ruling' do
            let(:dated) { row(3, '- Dec 21 2025: the human said keep') }
            let(:want) { [flag(3)] }

            it('flags it at its line') { expect(found(dated)).to eq(want) }
          end

          context 'with a name in the words of a timed ruling' do
            let(:timed) { row(3, '- 2025-12-21 10:30: the human said keep') }
            let(:want) { [flag(3)] }

            it('flags it at its line') { expect(found(timed)).to eq(want) }
          end

          context 'with a name in a key with no date' do
            let(:named) { row(3, '- the human now: keep it') }
            let(:want) { [flag(3)] }

            it('flags it at its line') { expect(found(named)).to eq(want) }
          end

          context 'with several rows naming the human' do
            let(:rows) do
              [
                row(2, '- moon: the human'),
                row(3, '- sol: the human'),
                row(4, '- mars: the human')
              ]
            end
            let(:lines) { found(*rows).map(&:first) }

            it('flags them at the row lines') { expect(lines).to eq([2, 3, 4]) }
          end

          context 'with the human after other words' do
            let(:after) { row(2, '- moon: the wind is strong the human') }
            let(:want) { [flag(2)] }

            it('flags it at the row line') { expect(found(after)).to eq(want) }
          end
        end
      end
    end
  end
end
