require_relative '../../../../lib/eli/pr/moves/lost'

module Eli
  RSpec.describe Pr::Moves::Lost do
    subject(:lines) { described_class.new(git, 'base', 'tip', 50).lines }

    let(:git) { Object.new }
    let(:rows) { [] }
    let(:note) { 'put the move and the edit in different PRs' }

    before do
      stub(git).status('base', 'tip', 50) { rows }
      stub(git).base('base', 'tip') { 'sha' }
    end

    context 'with a delete and an add of the same lines' do
      let(:rows) { [%w[D old.rb], %w[A new.rb]] }

      before do
        mock(git).show('sha', 'old.rb') { "a\nb\n" }
        mock(git).show('tip', 'new.rb') { "a\nb\n" }
      end

      it 'reports the add as a move of the delete' do
        expect(lines).to eq(["pr/move old.rb moved to new.rb, #{note}"])
      end
    end

    context 'with an add and no delete' do
      let(:rows) { [%w[A new.rb]] }

      before { dont_allow(git).show }

      it 'reads no file and reports nothing' do
        expect(lines).to eq([])
      end
    end

    context 'with a delete and no add' do
      let(:rows) { [%w[D old.rb]] }

      before { dont_allow(git).show }

      it 'reads no file and reports nothing' do
        expect(lines).to eq([])
      end
    end

    context 'with a delete and an add with no line in common' do
      let(:rows) { [%w[D old.rb], %w[A new.rb]] }

      before do
        mock(git).show('sha', 'old.rb') { "a\nb\n" }
        mock(git).show('tip', 'new.rb') { "x\ny\n" }
      end

      it 'reports no move' do
        expect(lines).to eq([])
      end
    end

    context 'with modified and renamed rows' do
      let(:rows) do
        [%w[M m.rb], %w[R100 r.rb r2.rb], %w[D old.rb], %w[A new.rb]]
      end

      before do
        mock(git).show('sha', 'old.rb') { "a\nb\n" }
        mock(git).show('tip', 'new.rb') { "a\nb\n" }
      end

      it 'reads only the deletes and the adds' do
        expect(lines).to eq(["pr/move old.rb moved to new.rb, #{note}"])
      end
    end

    context 'with two deletes and two adds' do
      let(:rows) { [%w[D d2.rb], %w[D d1.rb], %w[A a2.rb], %w[A a1.rb]] }
      let(:want) do
        [
          "pr/move d1.rb moved to a1.rb, #{note}",
          "pr/move d2.rb moved to a2.rb, #{note}"
        ]
      end

      before do
        mock(git).show('sha', 'd1.rb') { "a\nb\nc\n" }
        mock(git).show('sha', 'd2.rb') { "a\nb\nz\n" }
        mock(git).show('tip', 'a1.rb') { "a\nb\nc\n" }
        mock(git).show('tip', 'a2.rb') { "a\nb\nq\n" }
      end

      it 'pairs the best score first and each file once, sorted by new path' do
        expect(lines).to eq(want)
      end
    end
  end
end
