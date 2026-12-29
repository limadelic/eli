module Eli
  module Kinds
    RSpec.describe Pr::Wip do
      subject(:lines) { described_class.new(names, size, rules).lines }

      let(:names) { %w[main wip] }
      let(:files) { 1 }
      let(:added) { 0 }
      let(:size) { Object.new }
      let(:rules) { Object.new }

      before do
        stub(rules).max { { 'files' => 100, 'lines' => 5000 } }
        stub(size).files { files }
        stub(size).added { added }
      end

      it 'gives no lines within both caps' do
        expect(lines).to eq([])
      end

      context 'with files at the cap' do
        let(:files) { 100 }

        it 'gives no lines' do
          expect(lines).to eq([])
        end
      end

      context 'with lines at the cap' do
        let(:added) { 5000 }

        it 'gives no lines' do
          expect(lines).to eq([])
        end
      end

      context 'with 101 files' do
        let(:files) { 101 }

        it 'reports the files with no done' do
          expect(lines).to eq(['pr/size wip has 101 files and no done'])
        end
      end

      context 'with 5001 lines' do
        let(:added) { 5001 }

        it 'reports the lines with no done' do
          expect(lines).to eq(['pr/size wip has 5001 lines and no done'])
        end
      end

      context 'with both caps passed' do
        let(:files) { 101 }
        let(:added) { 5050 }
        let(:cuts) do
          [
            'pr/size wip has 101 files and no done',
            'pr/size wip has 5050 lines and no done'
          ]
        end

        it 'reports the files, then the lines' do
          expect(lines).to eq(cuts)
        end
      end

      context 'with a done' do
        let(:names) { %w[main wip done] }
        let(:files) { 101 }

        it 'gives no lines' do
          expect(lines).to eq([])
        end
      end

      context 'with no wip' do
        let(:names) { %w[main] }
        let(:files) { 101 }

        it 'gives no lines' do
          expect(lines).to eq([])
        end
      end
    end
  end
end
