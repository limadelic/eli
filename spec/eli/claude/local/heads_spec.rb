require_relative '../../../support/headings'

module Eli
  module Claude
    module Local
      RSpec.describe Heads do
        include_context 'with headings'

        def lines(found)
          found.map(&:line)
        end

        def heads(method, *texts)
          described_class.public_send(method, rows(*texts))
        end

        def owned(texts, text, line)
          described_class.owner(rows(*texts), row(text, line))
        end

        let(:repeated) { ['## Todo', '## Riley', '## Todo'] }
        it 'keeps the first of a repeated head' do
          expect(lines(heads(:unique, *repeated))).to eq([1, 2])
        end

        it 'takes a title only as an h1 at the top' do
          expect(lines(heads(:titled, '# mars', '## Rules'))).to eq([1])
        end

        it 'takes no locals h1 as a title' do
          expect(lines(heads(:titled, '# Locals'))).to eq([])
        end

        it 'takes an h1 lower down as no title' do
          expect(lines(heads(:titled, '## Rules', '# mars'))).to eq([])
        end

        it 'leaves the title out of the untitled heads' do
          expect(lines(heads(:untitled, '# mars', '## Rules'))).to eq([2])
        end

        it 'owns a row by the last head above it' do
          expect(owned(['## Riley', '## Todo'], '- x', 3).line).to eq(2)
        end

        it 'owns no row with no head above it' do
          expect(owned(['## Riley'], '- x', 1)).to be_nil
        end
      end
    end
  end
end
