RSpec.describe Eli::Local::Scan do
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
  let(:hit) { Eli::Local::Hit.new(line: 1, id: 'local/role', text: 'x') }

  before do
    stub(Eli::Local::Rows).new(text) { rows }
    stub(rows).both { [[:row], [:block]] }
    stub(check).hits(anything) { [] }
    stub(keyed).hits([:row, :block]) { [] }
    described_class::CHECKS.each do |klass|
      stub(klass).new(rules, kind, file) { check }
    end
    stub(Eli::Local::Checks::Row::Keyed).new(rules, kind, file) { keyed }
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

    before do
      stub(Eli::Local::Checks::Shape).new(rules, 'core', file) { shape }
      stub(shape).hits(anything) { [hit] }
    end

    it 'gives the shape hit' do
      expect(scan.hits).to eq([hit])
    end
  end

  context 'with a kind that is given' do
    let(:given) { 'fork' }
    let(:kind) { 'fork' }

    before { mock(Eli::Local::Checks::Swear).new(rules, 'fork', nil) { check } }

    it 'keeps the kind it is given for the swear check' do
      expect(scan.hits).to eq([])
    end
  end

  context 'with a text block under rules' do
    let(:swear) { Object.new }
    let(:nodate) { Object.new }

    before do
      stub(Eli::Local::Checks::Swear).new(rules, kind, file) { swear }
      stub(Eli::Local::Checks::Nodate).new(rules, kind, file) { nodate }
      stub(swear).hits(anything) { [] }
      stub(nodate).hits(anything) { [] }
      mock(swear).hits([:row]) { [] }
      mock(nodate).hits([:row]) { [] }
    end

    it 'feeds the swear and date checks no text block' do
      expect(scan.hits).to eq([])
    end
  end

  context 'with hits out of line order' do
    before do
      early = Eli::Local::Hit.new(line: 3, id: 'local/keyed', text: 'x')
      late = Eli::Local::Hit.new(line: 1, id: 'local/keyed', text: 'x')
      stub(check).hits(anything) { [early, late] }
    end

    it 'gives the hits in line order' do
      expect(scan.hits.map(&:line).uniq).to eq([1, 3])
    end
  end

  context 'with two hits on one line' do
    before do
      same_line = Eli::Local::Hit.new(line: 1, id: 'local/keyed', text: 'x')
      stub(check).hits(anything) { [hit, same_line] }
    end

    it 'gives the hits in id order' do
      expect(scan.hits.map(&:id).uniq).to eq(['local/keyed', 'local/role'])
    end
  end

  context 'in role mode' do
    let(:mode) { 'role' }
    let(:other) { Eli::Local::Hit.new(line: 3, id: 'local/keyed', text: 'x') }

    before do
      stub(Eli::Local::Checks::Need).new('role') { need }
      stub(need).hits([:row, :block]) { [hit] }
      stub(check).hits(anything) { [other] }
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
    let(:other) { Eli::Local::Hit.new(line: 3, id: 'local/keyed', text: 'x') }

    before do
      stub(Eli::Local::Checks::Need).new('gig') { need }
      stub(need).hits([:row, :block]) { [hit] }
      stub(check).hits(anything) { [other] }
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

    before { mock(Eli::Local::Checks::Gig).new(rules, 'fork', file) { check } }

    it 'keeps the gig check for a fork' do
      expect(scan.hits).to eq([])
    end
  end
end
