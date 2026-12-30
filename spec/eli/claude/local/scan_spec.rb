module Eli
  module Claude
    module Local
      RSpec.describe Scan do
        let(:text) { '## Rules' }
        let(:texts) { Object.new }
        let(:rows) { Object.new }
        let(:picks) { Object.new }
        let(:check) { Object.new }
        let(:path) { nil }
        let(:file) { 'core' }
        let(:given) { nil }
        let(:mode) { nil }
        let(:scan) do
          described_class.new(text, texts, path:, mode:, file: given)
        end
        let(:offense) { Offense.new(line: 1, id: 'local/role', text: 'x') }
        let(:found) { [] }

        before do
          stub(Rows).new(text) { rows }
          stub(rows).both { [[:row], [:block]] }
          mock(Rules::Picks).new(texts, file, path, text, mode) { picks }
          stub(picks).all { [check] }
          stub(check).offenses(anything) { found }
          stub(check).wide? { false }
        end

        context 'with a file that is no fork path' do
          it 'gives the checks the core file' do
            expect(scan.offenses).to eq([])
          end
        end

        context 'with a fork path' do
          let(:path) { 'CLAUDE.local.mars.md' }
          let(:file) { 'fork' }

          it 'gives the checks the fork file' do
            expect(scan.offenses).to eq([])
          end
        end

        context 'with a file that is a core path' do
          let(:path) { 'CLAUDE.local.md' }

          it 'gives the checks the core file' do
            expect(scan.offenses).to eq([])
          end
        end

        context 'with an offense from a check' do
          let(:found) { [offense] }

          it 'gives the offense' do
            expect(scan.offenses).to eq([offense])
          end
        end

        context 'with a file that is given' do
          let(:given) { 'fork' }
          let(:file) { 'fork' }

          it 'keeps the file it is given' do
            expect(scan.offenses).to eq([])
          end
        end

        context 'with a plan file' do
          let(:given) { 'plan' }
          let(:file) { 'plan' }
          let(:plan) { Object.new }
          let(:size) { Object.new }
          let(:plan_found) { Offense.new(line: 3, id: 'plan/shape', text: 'x') }
          let(:size_found) { Offense.new(line: 5, id: 'plan/size', text: 'x') }

          before do
            stub(picks).all { [size, plan] }
            stub(plan).offenses(anything) { [plan_found] }
            stub(plan).wide? { false }
            stub(size).offenses(anything) { [size_found] }
            stub(size).wide? { false }
          end

          it 'gives the plan offense and the size offense' do
            expect(scan.offenses).to eq([plan_found, size_found])
          end
        end

        context 'with a wide check and a narrow check' do
          let(:wide) { Object.new }
          let(:narrow) { Object.new }

          before do
            stub(picks).all { [wide, narrow] }
            stub(wide).wide? { true }
            stub(wide).offenses([:row, :block]) { [offense] }
            stub(narrow).wide? { false }
            mock(narrow).offenses([:row]) { [] }
          end

          it 'feeds the wide one the text block, the narrow one the rows' do
            expect(scan.offenses).to eq([offense])
          end
        end

        context 'with offenses out of line order' do
          let(:early) { Offense.new(line: 3, id: 'local/keyed', text: 'x') }
          let(:late) { Offense.new(line: 1, id: 'local/keyed', text: 'x') }
          let(:found) { [early, late] }

          it 'gives the offenses in line order' do
            expect(scan.offenses.map(&:line).uniq).to eq([1, 3])
          end
        end

        context 'with two offenses on one line' do
          let(:same_line) do
            Offense.new(line: 1, id: 'local/keyed', text: 'x')
          end
          let(:found) { [offense, same_line] }
          let(:ids) { scan.offenses.map(&:id).uniq }

          it 'gives the offenses in id order' do
            expect(ids).to eq(%w[local/keyed local/role])
          end
        end

        context 'in role mode' do
          let(:mode) { 'role' }
          let(:found) { [offense] }

          it 'gives the offense of the need in role mode' do
            expect(scan.offenses).to eq([offense])
          end
        end

        context 'in gig mode of a fork' do
          let(:mode) { 'gig' }
          let(:path) { 'CLAUDE.local.mars.md' }
          let(:file) { 'fork' }

          it 'gives no offense for a fork in gig mode' do
            expect(scan.offenses).to eq([])
          end
        end
      end
    end
  end
end
