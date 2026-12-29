module Eli
  module Schema
    module Checks
      RSpec.describe Regions do
        subject(:findings) do
          described_class.new(document, rules).findings.map do |finding|
            [finding.line, finding.region, finding.text]
          end
        end

        let(:document) do
          Object.new.tap { |doc| stub(doc).regions { regions } }
        end
        let(:rules) { { 'Mars' => nil, 'Moon' => nil, 'Sol' => nil } }
        let(:regions) { [] }
        let(:want) { [] }

        def region(name, line = nil)
          Claude::Md::Region.new(name, line)
        end

        context 'with headings in the list' do
          let(:regions) { [region('Mars', 1), region('Sol', 2)] }

          it('gives no findings') { expect(findings).to eq(want) }
        end

        context 'with a heading that is not a region' do
          let(:regions) { [region('Mars', 1), region('Pluto', 4)] }
          let(:want) { [[4, nil, 'Pluto is not a region']] }

          it('gives a finding on its line') { expect(findings).to eq(want) }
        end

        context 'with a required region the file does not have' do
          let(:rules) { { 'Mars' => { 'required' => true }, 'Moon' => nil } }
          let(:regions) { [region('Moon', 1)] }
          let(:want) { [[1, nil, 'Mars is missing']] }

          it('gives a finding on line 1') { expect(findings).to eq(want) }
        end

        context 'with a required region the file has' do
          let(:rules) { { 'Mars' => { 'required' => true } } }
          let(:regions) { [region('Mars', 1)] }

          it('gives no finding') { expect(findings).to eq(want) }
        end

        context 'with a required region in other case' do
          let(:rules) { { 'Mars' => { 'required' => true } } }
          let(:regions) { [region('MARS', 1)] }

          it('gives no finding') { expect(findings).to eq(want) }
        end

        context 'with a heading in capitals that is not a region' do
          let(:regions) { [region('PLUTO', 1)] }
          let(:want) { [[1, nil, 'PLUTO is not a region']] }

          it('prints it as the file writes it') { expect(findings).to eq(want) }
        end

        context 'with bullets before the first heading' do
          let(:regions) { [region(nil), region('Mars', 2)] }

          it('gives no finding') { expect(findings).to eq(want) }
        end

        context 'with a number and true as region names' do
          let(:rules) { { '1' => nil, 'true' => nil } }
          let(:regions) { [region('1', 1), region('true', 2)] }

          it('reads them as text') { expect(findings).to eq(want) }
        end

        context 'with an optional region the file does not have' do
          let(:rules) { { 'Mars' => { 'required' => false }, 'Moon' => nil } }

          it('gives no finding') { expect(findings).to eq(want) }
        end

        context 'with a stray and a missing region' do
          let(:rules) { { 'Mars' => { 'required' => true } } }
          let(:regions) { [region('Pluto', 4)] }
          let(:want) do
            [[4, nil, 'Pluto is not a region'], [1, nil, 'Mars is missing']]
          end

          it('gives the stray first') { expect(findings).to eq(want) }
        end
      end
    end
  end
end
