module Eli
  module Local
    RSpec.describe Scan do
      let(:text) { '## Rules' }
      let(:rules) { Object.new }
      let(:rows) { Object.new }
      let(:check) { Object.new }
      let(:keyed) { Object.new }
      let(:need) { Object.new }
      let(:file) { nil }
      let(:kind) { 'core' }
      let(:given) { nil }
      let(:mode) { nil }
      let(:scan) { described_class.new(text, rules, file:, mode:, kind: given) }
      let(:hit) { Hit.new(line: 1, id: 'local/role', text: 'x') }
      let(:found) { [] }
      let(:doubles) { { Eli::Local::Checks::Row::Keyed => keyed } }

      before do
        stub(Rows).new(text) { rows }
        stub(rows).both { [[:row], [:block]] }
        stub(check).hits(anything) { found }
        stub(keyed).hits([:row, :block]) { [] }
        stub(check).wide? { false }
        stub(keyed).wide? { true }
        stub(need).wide? { true }
        Eli::Local::Checks::Picks::CHECKS.each do |klass|
          stub(klass).new(rules, kind, file) { doubles.fetch(klass, check) }
        end
      end

      context 'with a file that is no fork path' do
        it 'gives each check the core kind' do
          expect(scan.hits).to eq([])
        end
      end

      context 'with a fork path' do
        let(:file) { 'CLAUDE.local.mars.md' }
        let(:kind) { 'fork' }

        before do
          mock(Eli::Local::Checks::Swear).new(rules, 'fork', file) { check }
        end

        it 'gives the swear check the fork kind' do
          expect(scan.hits).to eq([])
        end
      end

      context 'with a file that is a core path' do
        let(:file) { 'CLAUDE.local.md' }

        before do
          mock(Eli::Local::Checks::Swear).new(rules, 'core', file) { check }
        end

        it 'gives the swear check the core kind' do
          expect(scan.hits).to eq([])
        end
      end

      context 'with a shape hit' do
        let(:file) { 'CLAUDE.local.md' }
        let(:shape) { Object.new }
        let(:doubles) { super().merge(Eli::Local::Checks::Shape => shape) }

        before do
          stub(shape).hits(anything) { [hit] }
          stub(shape).wide? { false }
        end

        it 'gives the shape hit' do
          expect(scan.hits).to eq([hit])
        end
      end

      context 'with a kind that is given' do
        let(:given) { 'fork' }
        let(:kind) { 'fork' }

        before do
          mock(Eli::Local::Checks::Swear).new(rules, 'fork', nil) { check }
        end

        it 'keeps the kind it is given for the swear check' do
          expect(scan.hits).to eq([])
        end
      end

      context 'with a plan kind' do
        let(:given) { 'plan' }
        let(:kind) { 'plan' }
        let(:plan) { Object.new }
        let(:plan_hit) { Hit.new(line: 3, id: 'plan/shape', text: 'x') }
        let(:size) { Object.new }
        let(:size_hit) { Hit.new(line: 5, id: 'plan/size', text: 'x') }
        let(:cap) { Object.new }
        let(:linelen) { Object.new }
        let(:steps) { Object.new }

        let(:bullet) { Object.new }

        before do
          dont_allow(Eli::Local::Checks::Shape).new
          stub(Eli::Local::Checks::Plan::Shape).new(rules, 'plan', nil) { plan }
          stub(Eli::Local::Checks::Plan::Bullet)
            .new(rules, 'plan', nil) { bullet }
          stub(bullet).hits(anything) { [] }
          stub(Eli::Local::Checks::Plan::Cap).new(rules, 'plan', nil) { cap }
          stub(Eli::Local::Checks::Plan::Linelen)
            .new(rules, 'plan', nil) { linelen }
          stub(Eli::Local::Checks::Plan::Steps)
            .new(rules, 'plan', nil) { steps }
          stub(Eli::Local::Checks::Plan::Size).new(text) { size }
          stub(plan).hits(anything) { [plan_hit] }
          mock(size).hits(anything) { [size_hit] }
          stub(cap).hits(anything) { [] }
          stub(linelen).hits(anything) { [] }
          stub(steps).hits(anything) { [] }
          [plan, size, bullet, cap, linelen, steps].each do |double|
            stub(double).wide? { false }
          end
        end

        it 'gives the plan hit and the size hit' do
          expect(scan.hits).to eq([plan_hit, size_hit])
        end
      end

      context 'with a text block under rules' do
        let(:swear) { Object.new }
        let(:nodate) { Object.new }
        let(:doubles) do
          super().merge(
            Eli::Local::Checks::Swear => swear,
            Eli::Local::Checks::Nodate => nodate
          )
        end

        before do
          stub(swear).hits(anything) { [] }
          stub(nodate).hits(anything) { [] }
          stub(swear).wide? { false }
          stub(nodate).wide? { false }
          mock(swear).hits([:row]) { [] }
          mock(nodate).hits([:row]) { [] }
        end

        it 'feeds the swear and date checks no text block' do
          expect(scan.hits).to eq([])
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
          expect(scan.hits.map(&:id).uniq).to eq(['local/keyed', 'local/role'])
        end
      end

      context 'in role mode' do
        let(:mode) { 'role' }
        let(:other) { Hit.new(line: 3, id: 'local/keyed', text: 'x') }
        let(:found) { [other] }

        before do
          stub(Eli::Local::Checks::Need).new('role') { need }
          stub(need).hits([:row, :block]) { [hit] }
        end

        it 'swaps the role check for a need and keeps the others' do
          expect(scan.hits.map(&:id).uniq).to eq(['local/role', 'local/keyed'])
        end
      end

      context 'in gig mode of a core' do
        let(:mode) { 'gig' }

        before do
          stub(Eli::Local::Checks::Need).new('gig') { need }
          stub(need).hits([:row, :block]) { [hit] }
        end

        it 'swaps the gig check for a need' do
          expect(scan.hits).to eq([hit])
        end
      end

      context 'in gig mode of a core with the other checks' do
        let(:mode) { 'gig' }
        let(:other) { Hit.new(line: 3, id: 'local/keyed', text: 'x') }
        let(:found) { [other] }

        before do
          stub(Eli::Local::Checks::Need).new('gig') { need }
          stub(need).hits([:row, :block]) { [hit] }
          mock(Eli::Local::Checks::Role).new(rules, 'core', file) { check }
        end

        it 'keeps the role check and the others' do
          expect(scan.hits.map(&:id).uniq).to eq(['local/role', 'local/keyed'])
        end
      end

      context 'in gig mode of a fork' do
        let(:mode) { 'gig' }
        let(:file) { 'CLAUDE.local.mars.md' }
        let(:kind) { 'fork' }

        before do
          mock(Eli::Local::Checks::Gig).new(rules, 'fork', file) { check }
        end

        it 'keeps the gig check for a fork' do
          expect(scan.hits).to eq([])
        end
      end
    end
  end
end
