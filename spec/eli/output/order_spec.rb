module Eli
  module Output
    RSpec.describe Order do
      let(:memo) { described_class.memo }

      def sorted(names)
        names.sort_by { |name| described_class.key(name) }
      end

      it 'sorts a lowercase name before its uppercase form' do
        expect(sorted(%w[CLAUDE claude])).to eq(%w[claude CLAUDE])
      end

      it 'sorts letters across case' do
        expect(sorted(%w[b A c])).to eq(%w[A b c])
      end

      it 'sorts a capital letter by its lowercase' do
        expect(sorted(%w[B a])).to eq(%w[a B])
      end

      it 'sorts a punctuation mark before a digit and a letter' do
        expect(sorted(%w[a1 a-b ab])).to eq(%w[a-b a1 ab])
      end

      it 'ranks a punctuation mark by its place in the list' do
        expect(described_class.rank('@')).to eq([0, 17])
      end

      it 'sorts an accented letter next to its base letter' do
        expect(sorted(%w[f é e])).to eq(%w[e é f])
      end

      it 'keeps a mark with its letter' do
        expect(described_class.key('é')).to eq([[[3, 101]], [[769]], [0]])
      end

      it 'ranks a symbol by its code' do
        expect(described_class.rank('😀')).to eq([1, 128512])
      end

      it 'sorts an emoji after punctuation and before digits' do
        expect(sorted(%w[1 😀 -])).to eq(%w[- 😀 1])
      end

      context 'with plain text' do
        let(:text) { 'Plain text, 42 times.' }

        let(:table) { described_class.table_key(text) }

        it 'takes the sort key of plain text from a table' do
          expect(described_class.key(text)).to eq(table)
        end
      end

      it 'keys an ascii capital by its table cell' do
        expect(described_class.key('A')).to eq([[[3, 97]], [[]], [1]])
      end

      it 'keys an ascii digit by its table cell' do
        expect(described_class.key('1')).to eq([[[2, 1]], [[]], [0]])
      end

      it 'keys an ascii space by its table cell' do
        expect(described_class.key(' ')).to eq([[[0, 0]], [[]], [0]])
      end

      it 'keys an ascii punctuation mark by its table cell' do
        expect(described_class.key('-')).to eq([[[0, 2]], [[]], [0]])
      end

      it 'keys an ascii underscore by its table cell' do
        expect(described_class.key('_')).to eq([[[0, 1]], [[]], [0]])
      end

      it 'keys an ascii full stop by its table cell' do
        expect(described_class.key('.')).to eq([[[0, 8]], [[]], [0]])
      end

      it 'keys an ascii tab by its table cell' do
        expect(described_class.key("\t")).to eq([[[1, 9]], [[]], [0]])
      end

      it 'keys the last ascii code by its table cell' do
        expect(described_class.key("\x7F")).to eq([[[1, 127]], [[]], [0]])
      end

      it 'keys an empty text by no cells' do
        expect(described_class.key('')).to eq([[], [], []])
      end

      context 'with a mixed word' do
        let(:want) do
          [[[3, 117], [3, 110], [3, 105]], [[776], [], [776]], [1, 0, 0]]
        end

        it 'keys a mixed word by its letters and marks' do
          expect(described_class.key('Ünï')).to eq(want)
        end
      end

      it 'keys a repeated text from the memo' do
        expect(memo['CLAUDE.md'].equal?(memo['CLAUDE.md'])).to be(true)
      end
    end
  end
end
