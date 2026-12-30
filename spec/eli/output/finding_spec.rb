module Eli
  module Output
    RSpec.describe Finding do
      let(:found) { Finding.new(3, 'Mars', 'bad', 'a.md') }
      let(:bare) { Finding.new(3, 'Mars', 'bad') }
      let(:memo) { { 'a.md' => 1, 'bad' => 2 } }
      let!(:moved) { bare.at('x') }

      it('shows it') { expect(found.to_s).to eq('a.md:3 bad') }
      it('takes the new file') { expect(moved.file).to eq('x') }
      it('keeps the line and text') { expect(moved.to_s).to eq('x:3 bad') }
      it('keeps the region') { expect(moved.region).to eq('Mars') }
      it('leaves the first file') { expect(bare.file).to be_nil }
      it('keys by the memo') { expect(found.key(memo)).to eq([1, 3, 2]) }
    end
  end
end
