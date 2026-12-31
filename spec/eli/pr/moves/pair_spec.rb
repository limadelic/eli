require_relative '../../../../lib/eli/pr/moves/pair'

module Eli
  RSpec.describe Pr::Moves::Pair do
    subject(:pair) { described_class.new(old_body, new_body, 50) }

    let(:old_body) { Object.new }
    let(:new_body) { Object.new }

    before do
      stub(old_body).lines { old_lines }
      stub(new_body).lines { new_lines }
      stub(old_body).tally { old_lines.tally }
      stub(new_body).tally { new_lines.tally }
    end

    context 'with the same lines' do
      let(:old_lines) { %w[a b] }
      let(:new_lines) { %w[a b] }

      it 'scores 100' do
        expect(pair.score).to eq(100.0)
      end
    end

    context 'with half of the lines kept' do
      let(:old_lines) { %w[a b] }
      let(:new_lines) { %w[a c] }

      it 'scores 50' do
        expect(pair.score).to eq(50.0)
      end

      it 'is a move at 50' do
        expect(pair.move?).to be(true)
      end
    end

    context 'with an empty file' do
      let(:old_lines) { [] }
      let(:new_lines) { %w[a] }

      it 'scores 0' do
        expect(pair.score).to eq(0.0)
      end
    end

    context 'with two empty files' do
      let(:old_lines) { [] }
      let(:new_lines) { [] }

      it 'scores 0' do
        expect(pair.score).to eq(0.0)
      end
    end

    context 'with repeated lines' do
      let(:old_lines) { %w[end end end end } } } } x y] }
      let(:new_lines) { %w[end end end end } } } } p q] }

      it 'is a move by the count of each repeated line' do
        expect(pair.move?).to be(true)
      end
    end

    context 'with the same lines in reverse order' do
      let(:old_lines) { %w[a b c d] }
      let(:new_lines) { %w[d c b a] }

      it 'is no move' do
        expect(pair.move?).to be(false)
      end
    end
  end
end
