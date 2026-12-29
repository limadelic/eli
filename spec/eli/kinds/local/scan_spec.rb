module Eli
  module Kinds
    module Local
      RSpec.describe Scan do
        let(:text) { '## Rules' }
        let(:rules) { Object.new }
        let(:rows) { Object.new }
        let(:picks) { Object.new }
        let(:check) { Object.new }
        let(:file) { nil }
        let(:kind) { 'core' }
        let(:given) { nil }
        let(:mode) { nil }
        let(:scan) do
          described_class.new(text, rules, file:, mode:, kind: given)
        end
        let(:hit) { Hit.new(line: 1, id: 'local/role', text: 'x') }
        let(:found) { [] }

        before do
          stub(Rows).new(text) { rows }
          stub(rows).both { [[:row], [:block]] }
          mock(Checks::Picks).new(rules, kind, file, text, mode) { picks }
          stub(picks).all { [check] }
          stub(check).hits(anything) { found }
          stub(check).wide? { false }
        end

        context 'with a file that is no fork path' do
          it 'gives the checks the core kind' do
            expect(scan.hits).to eq([])
          end
        end

        context 'with a fork path' do
          let(:file) { 'CLAUDE.local.mars.md' }
          let(:kind) { 'fork' }

          it 'gives the checks the fork kind' do
            expect(scan.hits).to eq([])
          end
        end

        context 'with a file that is a core path' do
          let(:file) { 'CLAUDE.local.md' }

          it 'gives the checks the core kind' do
            expect(scan.hits).to eq([])
          end
        end

        context 'with a hit from a check' do
          let(:found) { [hit] }

          it 'gives the hit' do
            expect(scan.hits).to eq([hit])
          end
        end

        context 'with a kind that is given' do
          let(:given) { 'fork' }
          let(:kind) { 'fork' }

          it 'keeps the kind it is given' do
            expect(scan.hits).to eq([])
          end
        end

        context 'with a plan kind' do
          let(:given) { 'plan' }
          let(:kind) { 'plan' }
          let(:plan) { Object.new }
          let(:size) { Object.new }
          let(:plan_hit) { Hit.new(line: 3, id: 'plan/shape', text: 'x') }
          let(:size_hit) { Hit.new(line: 5, id: 'plan/size', text: 'x') }

          before do
            stub(picks).all { [size, plan] }
            stub(plan).hits(anything) { [plan_hit] }
            stub(plan).wide? { false }
            stub(size).hits(anything) { [size_hit] }
            stub(size).wide? { false }
          end

          it 'gives the plan hit and the size hit' do
            expect(scan.hits).to eq([plan_hit, size_hit])
          end
        end

        context 'with a wide check and a narrow check' do
          let(:wide) { Object.new }
          let(:narrow) { Object.new }

          before do
            stub(picks).all { [wide, narrow] }
            stub(wide).wide? { true }
            stub(wide).hits([:row, :block]) { [hit] }
            stub(narrow).wide? { false }
            mock(narrow).hits([:row]) { [] }
          end

          it 'feeds the wide one the text block, the narrow one the rows' do
            expect(scan.hits).to eq([hit])
          end
        end

        context 'with hits out of line order' do
          let(:early) { Hit.new(line: 3, id: 'local/keyed', text: 'x') }
          let(:late) { Hit.new(line: 1, id: 'local/keyed', text: 'x') }
          let(:found) { [early, late] }

          it 'gives the hits in line order' do
            expect(scan.hits.map(&:line).uniq).to eq([1, 3])
          end
        end

        context 'with two hits on one line' do
          let(:same_line) do
            Hit.new(line: 1, id: 'local/keyed', text: 'x')
          end
          let(:found) { [hit, same_line] }

          it 'gives the hits in id order' do
            expect(scan.hits.map(&:id).uniq).to eq(%w[local/keyed local/role])
          end
        end

        context 'in role mode' do
          let(:mode) { 'role' }
          let(:found) { [hit] }

          it 'gives the hit of the need in role mode' do
            expect(scan.hits).to eq([hit])
          end
        end

        context 'in gig mode of a fork' do
          let(:mode) { 'gig' }
          let(:file) { 'CLAUDE.local.mars.md' }
          let(:kind) { 'fork' }

          it 'gives no hit for a fork in gig mode' do
            expect(scan.hits).to eq([])
          end
        end
      end
    end
  end
end
