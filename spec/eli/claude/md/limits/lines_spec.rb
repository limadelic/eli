module Eli
  module Claude
    module Md
      module Limits
        RSpec.describe Lines do
          subject(:findings) do
            described_class.new(document, max).findings.map do |finding|
              [finding.line, finding.region, finding.text]
            end
          end

          let(:document) { Object.new.tap { |doc| stub(doc).size { lines } } }
          let(:lines) { 200 }
          let(:max) { 200 }
          let(:want) { [] }

          context 'with lines at the max' do
            it('gives no findings') { expect(findings).to eq(want) }
          end

          context 'with one line' do
            let(:lines) { 1 }

            it('gives no findings') { expect(findings).to eq(want) }
          end

          context 'with a line over the max' do
            let(:lines) { 201 }
            let(:want) { [[201, nil, 'lines 201 > 200']] }

            it('gives a finding past the max') { expect(findings).to eq(want) }
          end

          context 'with three lines and a max of two' do
            let(:lines) { 3 }
            let(:max) { 2 }
            let(:want) { [[3, nil, 'lines 3 > 2']] }

            it('takes the max from its value') { expect(findings).to eq(want) }
          end
        end
      end
    end
  end
end
