module Eli
  module Claude
    module Md
      RSpec.describe Loose do
        let(:node) { Object.new }
        let(:lead) { kid(:para, 1) }
        let(:loose) do
          stub(node).line { 1 }
          stub(node).children { [lead, kid(:para, 3), kid(:para, 5)] }
          described_class.new(node)
        end

        it 'drops the lead paragraph' do
          expect(loose.kids.map { |found| found.line }).to eq([3, 5])
        end

        it 'gives each kid its line in the file' do
          expect(loose.kids.map { |found| loose.line(found) }).to eq([3, 5])
        end

        it 'keeps only the kinds asked for' do
          expect(loose.kids([:item])).to eq([])
        end

        def kid(kind, line)
          Object.new.tap do |found|
            stub(found).kind { kind }
            stub(found).line { line }
          end
        end
      end
    end
  end
end
