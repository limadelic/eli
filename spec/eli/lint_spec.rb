RSpec.describe Eli::Lint do
  subject(:lines) { described_class.new('moon', home, 'mars').lines }

  let(:home) { '/mars' }
  let(:path) { '/mars/moon.md' }
  let(:text) { "# Moon\n" }
  let(:exists) { true }
  let(:readable) { true }
  let(:read) { text }
  let(:faults) { [] }
  let(:checks) { { 'lines' => 2 } }
  let(:first) { Object.new }
  let(:config) { Object.new }
  let(:template) { Object.new }
  let(:document) { Object.new }
  let(:checker) { Object.new }

  before do
    stub(Eli::Template).new('moon') { first }
    stub(first).file { '~/moon.md' }
    stub(Eli::Settings::Config).new('/mars', '/mars', 'mars') { config }
    stub(config).section('moon') { {} }
    stub(config).label { '.eli.yml' }
    stub(Eli::Template).new('moon', Eli::Checks, {}, '.eli.yml') { template }
    stub(template).file { '~/moon.md' }
    stub(template).checks { checks }
    stub(File).file?(path) { exists }
    stub(File).readable?(path) { readable }
    stub(Eli::Utf8).read(path) { read }
    stub(Eli::Md::Document).new(text, '/mars') { document }
    stub(Eli::Checks::Lines).new(document, 2) { checker }
    stub(checker).faults { faults }
  end

  it 'gives no lines when the file is clean' do
    expect(lines).to eq([])
  end

  context 'when the file is missing' do
    let(:exists) { false }

    it 'raises that there is no file' do
      expect { lines }.to raise_error(Eli::Error, 'no ~/moon.md')
    end
  end

  context 'when the file cannot be read' do
    let(:readable) { false }

    it 'raises that the file cannot be read' do
      expect { lines }.to raise_error(Eli::Error, '~/moon.md cannot be read')
    end
  end

  context 'when the file is wide' do
    let(:read) { raise Eli::Wide, '/mars/moon.md is not UTF-8' }

    it 'raises that the file is not UTF-8' do
      expect { lines }.to raise_error(Eli::Error, '~/moon.md is not UTF-8')
    end
  end

  context 'with a fault' do
    let(:faults) { [Eli::Fault.new(3, nil, 'lines 3 > 2')] }

    it 'gives the fault with its file and line' do
      expect(lines).to eq(['~/moon.md:3 lines 3 > 2'])
    end
  end

  context 'with a fault in a region' do
    let(:faults) { [Eli::Fault.new(3, 'Moon', 'bullets 3 > 2')] }

    it 'gives the region before the text' do
      expect(lines).to eq(['~/moon.md:3 Moon bullets 3 > 2'])
    end
  end

  context 'with two checks at once' do
    let(:checks) { { 'lines' => 2, 'bullets' => 2 } }
    let(:faults) { [Eli::Fault.new(5, nil, 'lines 5 > 2')] }
    let(:region) { Object.new }
    let(:bullet) { Object.new }
    let(:bullet_hits) { [Eli::Fault.new(3, 'Moon', 'bullets 3 > 1')] }

    before do
      stub(Eli::Checks::Bullets).whole? { false }
      stub(document).regions { [region] }
      stub(region).name { 'Moon' }
      stub(template).limit('Moon', 'bullets', 2) { 1 }
      stub(Eli::Checks::Bullets).new(region, 1) { bullet }
      stub(bullet).faults { bullet_hits }
    end

    it 'sorts the faults of both checks by line' do
      expect(lines)
        .to eq(['~/moon.md:3 Moon bullets 3 > 1', '~/moon.md:5 lines 5 > 2'])
    end
  end

  context 'with a check that runs per region' do
    let(:checks) { { 'bullets' => 2 } }
    let(:region) { Object.new }
    let(:checker) { Object.new }
    let(:faults) { [Eli::Fault.new(3, 'Moon', 'bullets 3 > 1')] }

    before do
      stub(Eli::Checks::Bullets).whole? { false }
      stub(document).regions { [region] }
      stub(region).name { 'Moon' }
      stub(template).limit('Moon', 'bullets', 2) { 1 }
      stub(Eli::Checks::Bullets).new(region, 1) { checker }
    end

    it 'checks each region with its own limit' do
      expect(lines).to eq(['~/moon.md:3 Moon bullets 3 > 1'])
    end
  end

  context 'with two faults on one line' do
    let(:faults) do
      [Eli::Fault.new(3, nil, 'first'), Eli::Fault.new(3, nil, 'second')]
    end

    it 'keeps their order' do
      expect(lines).to eq(['~/moon.md:3 first', '~/moon.md:3 second'])
    end
  end
end
