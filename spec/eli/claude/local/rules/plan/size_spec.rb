module Eli
  module Claude
    module Local
      module Rules
        module Plan
          RSpec.describe Size do
            subject(:found) do
              described_class.new(text).offenses([]).map do |offense|
                [offense.line, offense.id, offense.text]
              end
            end

            let(:rules) { Object.new }
            let(:want) { [] }

            before do
              stub(Outline).new { rules }
              stub(rules).lines { 100 }
            end

            context 'with a plan at the max' do
              let(:text) { "moon\n" * 100 }

              it('gives no offenses') { expect(found).to eq(want) }
            end

            context 'with a plan one line over the max' do
              let(:text) { "moon\n" * 101 }
              let(:want) { [[101, 'plan/size', 'lines 101 > 100']] }

              it('gives an offense on the line past the max') do
                expect(found).to eq(want)
              end
            end
          end
        end
      end
    end
  end
end
