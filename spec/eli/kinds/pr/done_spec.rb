module Eli
  module Kinds
    RSpec.describe Pr::Done do
      subject(:lines) { described_class.new(names, size, rules).lines }

      let(:names) { %w[main done] }
      let(:files) { 51 }
      let(:added) { 0 }
      let(:min) { 'min is over 50 files or over 2000 lines' }
      let(:size) { Object.new }
      let(:rules) { Object.new }

      before do
        stub(size).files { files }
        stub(size).added { added }
        stub(rules).max { { 'files' => 100, 'lines' => 5000 } }
        stub(rules).min { { 'files' => 50, 'lines' => 2000 } }
      end

      it 'is clean at 51 files' do
        expect(lines).to eq([])
      end

      context 'with files at the max' do
        let(:files) { 100 }

        it 'is clean at 100 files' do
          expect(lines).to eq([])
        end
      end

      context 'with files over the max' do
        let(:files) { 101 }

        it 'reports 101 files over the max' do
          expect(lines).to eq(['pr/size done has 101 files, max is 100'])
        end
      end

      context 'with lines at the max' do
        let(:added) { 5000 }

        it 'is clean at 5000 lines' do
          expect(lines).to eq([])
        end
      end

      context 'with lines over the max' do
        let(:added) { 5001 }

        it 'reports 5001 lines over the max' do
          expect(lines).to eq(['pr/size done has 5001 lines, max is 5000'])
        end
      end

      context 'with lines over the min' do
        let(:files) { 1 }
        let(:added) { 2001 }

        it 'is clean at 2001 lines' do
          expect(lines).to eq([])
        end
      end

      context 'with files and lines under the min' do
        let(:files) { 50 }
        let(:added) { 50 }
        let(:want) { ["pr/size done has 50 files and 50 lines, #{min}"] }

        it 'reports 50 files and 50 lines under the min' do
          expect(lines).to eq(want)
        end
      end

      context 'with lines at the min' do
        let(:files) { 1 }
        let(:added) { 2000 }
        let(:want) { ["pr/size done has 1 files and 2000 lines, #{min}"] }

        it 'reports 2000 lines under the min' do
          expect(lines).to eq(want)
        end
      end

      context 'with no sizeerence from main' do
        let(:files) { 0 }

        it 'is clean with no sizeerence from main' do
          expect(lines).to eq([])
        end
      end

      context 'without done in the names' do
        let(:names) { %w[main wip] }
        let(:files) { 18 }
        let(:added) { 225 }

        it 'is clean with no done' do
          expect(lines).to eq([])
        end
      end
    end
  end
end
