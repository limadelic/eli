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
        let(:kind) { 'core' }
        let(:given) { nil }
        let(:mode) { nil }
        let(:scan) do
          described_class.new(text, texts, path:, mode:, file: given)
        end
        let(:finding) { Finding.new(line: 1, id: 'local/role', text: 'x') }
        let(:found) { [] }

        before do
          stub(Rows).new(text) { rows }
          stub(rows).both { [[:row], [:block]] }
          mock(Rules::Picks).new(texts, kind, path, text, mode) { picks }
          stub(picks).all { [check] }
          stub(check).findings(anything) { found }
          stub(check).wide? { false }
        end

        context 'with a file that is no fork path' do
          it 'gives the checks the core kind' do
            expect(scan.findings).to eq([])
          end
        end

        context 'with a fork path' do
          let(:path) { 'CLAUDE.local.mars.md' }
          let(:kind) { 'fork' }

          it 'gives the checks the fork kind' do
            expect(scan.findings).to eq([])
          end
        end

        context 'with a file that is a core path' do
          let(:path) { 'CLAUDE.local.md' }

          it 'gives the checks the core kind' do
            expect(scan.findings).to eq([])
          end
        end

        context 'with a finding from a check' do
          let(:found) { [finding] }

          it 'gives the finding' do
            expect(scan.findings).to eq([finding])
          end
        end

        context 'with a kind that is given' do
          let(:given) { 'fork' }
          let(:kind) { 'fork' }

          it 'keeps the kind it is given' do
            expect(scan.findings).to eq([])
          end
        end

        context 'with a plan kind' do
          let(:given) { 'plan' }
          let(:kind) { 'plan' }
          let(:plan) { Object.new }
          let(:size) { Object.new }
          let(:plan_found) { Finding.new(line: 3, id: 'plan/shape', text: 'x') }
          let(:size_found) { Finding.new(line: 5, id: 'plan/size', text: 'x') }

          before do
            stub(picks).all { [size, plan] }
            stub(plan).findings(anything) { [plan_found] }
            stub(plan).wide? { false }
            stub(size).findings(anything) { [size_found] }
            stub(size).wide? { false }
          end

          it 'gives the plan finding and the size finding' do
            expect(scan.findings).to eq([plan_found, size_found])
          end
        end

        context 'with a wide check and a narrow check' do
          let(:wide) { Object.new }
          let(:narrow) { Object.new }

          before do
            stub(picks).all { [wide, narrow] }
            stub(wide).wide? { true }
            stub(wide).findings([:row, :block]) { [finding] }
            stub(narrow).wide? { false }
            mock(narrow).findings([:row]) { [] }
          end

          it 'feeds the wide one the text block, the narrow one the rows' do
            expect(scan.findings).to eq([finding])
          end
        end

        context 'with findings out of line order' do
          let(:early) { Finding.new(line: 3, id: 'local/keyed', text: 'x') }
          let(:late) { Finding.new(line: 1, id: 'local/keyed', text: 'x') }
          let(:found) { [early, late] }

          it 'gives the findings in line order' do
            expect(scan.findings.map(&:line).uniq).to eq([1, 3])
          end
        end

        context 'with two findings on one line' do
          let(:same_line) do
            Finding.new(line: 1, id: 'local/keyed', text: 'x')
          end
          let(:found) { [finding, same_line] }
          let(:ids) { scan.findings.map(&:id).uniq }

          it 'gives the findings in id order' do
            expect(ids).to eq(%w[local/keyed local/role])
          end
        end

        context 'in role mode' do
          let(:mode) { 'role' }
          let(:found) { [finding] }

          it 'gives the finding of the need in role mode' do
            expect(scan.findings).to eq([finding])
          end
        end

        context 'in gig mode of a fork' do
          let(:mode) { 'gig' }
          let(:path) { 'CLAUDE.local.mars.md' }
          let(:kind) { 'fork' }

          it 'gives no finding for a fork in gig mode' do
            expect(scan.findings).to eq([])
          end
        end
      end
    end
  end
end
