module Eli
  module Kinds
    RSpec.describe Pr::Diff do
      subject(:diff) { described_class.new(text) }

      context 'with two files' do
        let(:text) { "3\t0\ta.md\n1\t2\tb.md\n" }

        it('counts a file for each numstat row') { expect(diff.files).to eq(2) }
        it('adds the added lines of each row') { expect(diff.added).to eq(4) }
      end

      context 'with a binary row' do
        let(:text) { "-\t-\tlogo.png\n5\t1\tb.md\n" }

        it('counts the binary row as a file') { expect(diff.files).to eq(2) }
        it('counts the binary row as 0 lines') { expect(diff.added).to eq(5) }
      end

      context 'with no numstat' do
        let(:text) { '' }

        it('has no files') { expect(diff.files).to eq(0) }
        it('has no added lines') { expect(diff.added).to eq(0) }
      end
    end
  end
end
