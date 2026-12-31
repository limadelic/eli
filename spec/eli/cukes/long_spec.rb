module Eli
  module Cukes
    RSpec.describe Long do
      subject(:found) do
        described_class.new([row], 100).findings.map { |f| [f.line, f.text] }
      end

      let(:row) do
        Object.new.tap do |node|
          stub(node).line { 4 }
          stub(node).text { text }
        end
      end

      context 'when a line is over the limit' do
        let(:text) { 'a' * 101 }

        it 'gives the count and the advice' do
          expect(found).to eq([[4, 'line 101 > 100, write a shorter one']])
        end
      end

      context 'when a line is at the limit' do
        let(:text) { 'a' * 100 }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end
    end
  end
end
