module Eli
  module Kinds
    RSpec.describe Pr::Branches do
      subject(:lines) { described_class.new(names, extra, rules).lines }

      let(:rules) { Object.new }
      let(:names) { %w[main wip done] }
      let(:extra) { [] }
      let(:branches) { %w[main wip done] }

      before do
        stub(rules).branches { branches }
      end

      it 'is clean when the names are main, wip and done' do
        expect(lines).to eq([])
      end

      context 'with one stray' do
        let(:names) { %w[main wip moon] }

        it 'reports one stray' do
          expect(lines).to eq(['pr/branches moon is not main, wip or done'])
        end
      end

      context 'with two strays' do
        let(:names) { %w[main moon wip sol] }
        let(:want) { ['pr/branches moon, sol is not main, wip or done'] }

        it 'reports two strays in one line' do
          expect(lines).to eq(want)
        end
      end

      context 'with a name in the extra names' do
        let(:names) { %w[main wip mars] }
        let(:extra) { %w[mars] }

        it 'is clean with a name in the extra names' do
          expect(lines).to eq([])
        end
      end

      context 'with a stray and an extra name' do
        let(:names) { %w[main wip moon] }
        let(:extra) { %w[mars] }
        let(:want) { ['pr/branches moon is not main, wip, done or mars'] }

        it 'lists the extra names in the allowed list' do
          expect(lines).to eq(want)
        end
      end

      context 'with sol as a branch' do
        let(:names) { %w[main wip moon] }
        let(:branches) { %w[main wip sol] }

        it 'lists sol in the allowed list' do
          expect(lines).to eq(['pr/branches moon is not main, wip or sol'])
        end
      end
    end
  end
end
