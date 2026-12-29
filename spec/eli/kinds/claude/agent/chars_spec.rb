module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Chars do
          Text = Eli::Claude::Md::Blocks::Text

          subject(:findings) do
            described_class.new(body, max).findings.map do |finding|
              [finding.line, finding.region, finding.text]
            end
          end

          let(:body) { Object.new }
          let(:step) { Object.new }
          let(:max) { 9 }

          before do
            stub(body).steps { [step] }
            stub(step).line { 6 }
            stub(Text).squeeze('mars  moon') { 'mars moon' }
          end

          context 'when the step is a table of mars and moon' do
            before do
              stub(Table).plain(step) { 'mars  moon' }
            end

            it 'gives no finding for a step within the limit' do
              expect(findings).to eq([])
            end

            context 'when the step is over the limit' do
              let(:max) { 8 }

              it 'gives the line, region and count of the step' do
                expect(findings).to eq([[6, nil, 'step 9 > 8, cut 1']])
              end
            end
          end

          context 'when the table text of the step is read' do
            let(:max) { 8 }

            before do
              mock(Table).plain(step) { 'mars  moon' }.once
            end

            it 'reads it once' do
              findings
            end
          end
        end
      end
    end
  end
end
