module Eli
  module Claude
    module Local
      module Rules
        module Plan
          RSpec.describe Size do
            subject(:found) do
              described_class.new(text).findings([]).map do |finding|
                [finding.line, finding.id, finding.text]
              end
            end

            let(:rules) { Object.new }
            let(:want) { [] }

            before do
              stub(Outline).new('plan') { rules }
              stub(rules).lines { 100 }
            end

            context 'with a plan at the max' do
              let(:text) { "moon\n" * 100 }

              it('gives no findings') { expect(found).to eq(want) }
            end

            context 'with a plan one line over the max' do
              let(:text) { "moon\n" * 101 }
              let(:want) { [[101, 'plan/size', 'lines 101 > 100']] }

              it('gives a finding on the line past the max') do
                expect(found).to eq(want)
              end
            end
          end
        end
      end
    end
  end
end
