module Eli
  RSpec.describe Claude::Global::Lint do
    let(:error) { Output::Error }
    subject(:lines) { described_class.new(home, 'mars').lines }

    let(:home) { '/mars' }
    let(:yml) { described_class::PATH }
    let(:path) { '/mars/moon.md' }
    let(:text) { "# Moon\n" }
    let(:exists) { true }
    let(:file) { true }
    let(:readable) { true }
    let(:read) { text }
    let(:findings) { [] }
    let(:checks) { { 'lines' => 2 } }
    let(:first) { Object.new }
    let(:config) { Object.new }
    let(:template) { Object.new }
    let(:document) { Object.new }
    let(:checker) { Object.new }
    let(:lines_check) { Object.new }
    let(:bullets_kind) { Object.new }

    before do
      stub(described_class::Template)
        .new(yml, Claude::Global::Rules) { first }
      stub(first).file { '~/moon.md' }
      stub(Config::Layers::Values).new('/mars', '/mars', 'mars') { config }
      stub(config).section('global') { {} }
      stub(config).label { '.eli.yml' }
      stub(described_class::Template)
        .new(yml, Claude::Global::Rules, {}, '.eli.yml') { template }
      stub(template).file { '~/moon.md' }
      stub(template).checks { checks }
      stub(described_class::Disk).exist?(path) { exists }
      stub(described_class::Disk).file?(path) { file }
      stub(described_class::Disk).readable?(path) { readable }
      stub(described_class::Disk).read(path) { read }
      stub(Claude::Md::Document).new(text, '/mars') { document }
      stub(document).lines { [] }
      stub(Claude::Global::Rules).check('lines') { lines_check }
      stub(lines_check).whole? { true }
      stub(lines_check).new(document, 2) { checker }
      stub(checker).findings { findings }
    end

    it 'gives no lines when the file is clean' do
      expect(lines).to eq([])
    end

    describe '#spec' do
      subject(:block) { described_class.new(home, 'mars').spec }

      let(:exists) { false }

      before { stub(template).text { 'file: ~/moon.md' } }

      it('gives the template text with no file') do
        expect(block).to eq('file: ~/moon.md')
      end
    end

    context 'when the file is missing' do
      let(:exists) { false }
      let(:message) { 'no global yet, write your rules in ~/moon.md' }

      it 'raises that there is no file' do
        expect { lines }.to raise_error(error, message)
      end
    end

    context 'when the path is a folder' do
      let(:file) { false }

      it 'raises that the file cannot be read' do
        expect { lines }.to raise_error(error, '~/moon.md cannot be read')
      end
    end

    context 'when the file cannot be read' do
      let(:readable) { false }

      it 'raises that the file cannot be read' do
        expect { lines }.to raise_error(error, '~/moon.md cannot be read')
      end
    end

    context 'when the folder is gone' do
      let(:gone) { 'this folder is gone, cd to a folder that exists' }

      it 'raises that the folder is gone' do
        expect { described_class.new(home, nil) }.to raise_error(error, gone)
      end
    end

    context 'when the file is wide' do
      let(:read) { raise Config::Utf16, '/mars/moon.md is not UTF-8' }

      it 'raises that the file is not UTF-8' do
        expect { lines }.to raise_error(error, '~/moon.md is not UTF-8')
      end
    end

    context 'with a finding' do
      let(:findings) { [Output::Finding.new(3, nil, 'lines 3 > 2')] }

      it 'gives the finding with its file and line' do
        expect(lines).to eq(['~/moon.md:3 lines 3 > 2'])
      end
    end

    context 'with a finding in a region' do
      let(:findings) { [Output::Finding.new(3, 'Moon', 'bullets 3 > 2')] }

      it 'gives the region before the text' do
        expect(lines).to eq(['~/moon.md:3 Moon bullets 3 > 2'])
      end
    end

    context 'with a region check' do
      let(:region) { Object.new }

      before do
        stub(Claude::Global::Rules).check('bullets') { bullets_kind }
        stub(bullets_kind).whole? { false }
        stub(document).regions { [region] }
        stub(region).name { 'Moon' }
        stub(template).limit('Moon', 'bullets', { 'max' => 2 }) do
          { 'max' => 1 }
        end
      end

      context 'with two checks at once' do
        let(:checks) { { 'lines' => 2, 'bullets' => { 'max' => 2 } } }
        let(:findings) { [Output::Finding.new(5, nil, 'lines 5 > 2')] }
        let(:bullet) { Object.new }
        let(:bullet_found) do
          [Output::Finding.new(3, 'Moon', 'bullets 3 > 1')]
        end

        before do
          stub(bullets_kind).new(region, { 'max' => 1 }) { bullet }
          stub(bullet).findings { bullet_found }
        end

        let(:wanted) do
          ['~/moon.md:3 Moon bullets 3 > 1', '~/moon.md:5 lines 5 > 2']
        end
        it 'sorts the findings of both checks by line' do
          expect(lines).to eq(wanted)
        end
      end

      context 'with a check that runs per region' do
        let(:checks) { { 'bullets' => { 'max' => 2 } } }
        let(:findings) do
          [Output::Finding.new(3, 'Moon', 'bullets 3 > 1')]
        end

        before do
          stub(bullets_kind).new(region, { 'max' => 1 }) { checker }
        end

        it 'checks each region with its own limit' do
          expect(lines).to eq(['~/moon.md:3 Moon bullets 3 > 1'])
        end
      end
    end

    context 'with two findings on one line' do
      let(:findings) do
        [
          Output::Finding.new(3, nil, 'first'),
          Output::Finding.new(3, nil, 'second')
        ]
      end

      it 'keeps their order' do
        expect(lines).to eq(['~/moon.md:3 first', '~/moon.md:3 second'])
      end
    end
  end
end
