module Eli
  module Kinds
    RSpec.describe Pr::Branch do
      subject(:lines) { described_class.new(git).lines }

      let(:git) { Object.new }
      let(:branch) { 'wip' }

      before do
        stub(git).branch { branch }
      end

      it 'is clean on wip' do
        expect(lines).to eq([])
      end

      context 'when the branch is moon' do
        let(:branch) { 'moon' }

        it 'says moon is not wip' do
          expect(lines).to eq(['pr/branch is moon, use wip'])
        end
      end

      context 'when the branch is main' do
        let(:branch) { 'main' }

        it 'says main is not wip' do
          expect(lines).to eq(['pr/branch is main, use wip'])
        end
      end

      context 'when HEAD is detached' do
        let(:branch) { '' }

        it 'says a detached HEAD is detached' do
          expect(lines).to eq(['pr/branch is detached, use wip'])
        end
      end
    end
  end
end
