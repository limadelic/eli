module Eli
  RSpec.describe Pr::Refs do
    subject(:refs) { described_class.new(git) }

    let(:git) { Object.new }
    let(:heads) { %w[main sol] }
    let(:origin_main) { false }
    let(:origin_done) { false }
    let(:origin_sol) { false }
    let(:merged) { false }

    before do
      stub(git).heads { heads }
      stub(git).ref?('main') { origin_main }
      stub(git).ref?('done') { origin_done }
      stub(git).ref?('sol') { origin_sol }
      stub(git).merged? { merged }
    end

    describe '#main?' do
      it 'is true with a local main' do
        expect(refs.main?).to be(true)
      end

      context 'with only an origin main' do
        let(:heads) { %w[sol] }
        let(:origin_main) { true }

        it 'is true' do
          expect(refs.main?).to be(true)
        end
      end

      context 'with no main' do
        let(:heads) { %w[sol] }

        it 'is false' do
          expect(refs.main?).to be(false)
        end
      end
    end

    describe '#names' do
      it 'names the local branches' do
        expect(refs.names).to eq(%w[main sol])
      end

      context 'with origin done' do
        let(:origin_done) { true }

        it 'names done too' do
          expect(refs.names).to eq(%w[main sol done])
        end
      end

      context 'with a local done' do
        let(:heads) { %w[done main sol] }
        let(:origin_done) { true }

        it 'names done one time' do
          expect(refs.names).to eq(%w[done main sol])
        end
      end

      context 'with origin done merged into main' do
        let(:origin_done) { true }
        let(:merged) { true }

        it 'does not name done' do
          expect(refs.names).to eq(%w[main sol])
        end
      end

      context 'with a local done merged into main' do
        let(:heads) { %w[done main sol] }
        let(:merged) { true }

        it 'does not name done' do
          expect(refs.names).to eq(%w[main sol])
        end
      end

      context 'without a done' do
        before { dont_allow(git).merged? }

        it { expect(refs.names).to eq(%w[main sol]) }
      end

      context 'with origin done not merged, read three times' do
        let(:origin_done) { true }
        let(:asks) { [] }

        before do
          stub(git).merged? do
            asks << true
            false
          end
        end

        it { expect { 3.times { refs.names } }.to change(asks, :size).by(1) }
      end
    end

    describe '#base' do
      it 'bases on local main when origin has no main' do
        expect(refs.base).to eq('heads/main')
      end

      context 'with origin main' do
        let(:origin_main) { true }

        it 'bases on origin main' do
          expect(refs.base).to eq('origin/main')
        end
      end
    end

    describe '#tip' do
      it 'tips done at local done when origin has no done' do
        expect(refs.tip('done')).to eq('heads/done')
      end

      context 'with origin done' do
        let(:origin_done) { true }

        it 'tips done at origin done' do
          expect(refs.tip('done')).to eq('origin/done')
        end

        it 'tips sol at local sol' do
          expect(refs.tip('sol')).to eq('heads/sol')
        end
      end

      context 'with origin sol' do
        let(:origin_sol) { true }

        it 'tips sol at local sol even when origin has sol' do
          expect(refs.tip('sol')).to eq('heads/sol')
        end
      end
    end
  end
end
