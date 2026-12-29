module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Table do
          Inline = Eli::Claude::Md::Reader::Inline

          subject(:plain) { described_class.plain(block) }

          let(:block) { Object.new }
          let(:table) { "| aa | bb | \n| - | - |\n| cc | dd |" }

          before do
            stub(block).kind { :para }
            stub(block).text { table }
            stub(block).own { '' }
            stub(block).children { nil }
            stub(Inline).plain('aa') { 'aa' }
            stub(Inline).plain('bb') { 'bb' }
            stub(Inline).plain('cc') { 'cc' }
            stub(Inline).plain('dd') { 'dd' }
          end

          it 'gives the cells of a table joined by one space' do
            expect(plain).to eq('aa bb cc dd')
          end

          context 'when the table is in a list item' do
            subject(:plain) { described_class.plain(item) }

            let(:item) { Object.new }

            before do
              stub(item).kind { :bullet }
              stub(item).own { 'mars' }
              stub(item).children { [block] }
            end

            it 'gives the own text and then the cells' do
              expect(plain).to eq('mars aa bb cc dd')
            end
          end

          context 'when the step has no table' do
            let(:table) { 'mars moon' }

            before do
              stub(block).own { 'mars moon' }
            end

            it 'gives its text' do
              expect(plain).to eq('mars moon')
            end
          end
        end
      end
    end
  end
end
