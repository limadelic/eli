require_relative '../../../../spec_helper'

module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Steps do
          let(:body) { Object.new }
          let(:groups) { [[step(6), step(8), step(10)]] }

          before do
            stub(body).groups { groups }
          end

          def step(line)
            Object.new.tap { |node| stub(node).line { line } }
          end

          def regions
            described_class.new(body, 2).findings.map(&:region)
          end

          def findings(max)
            described_class.new(body, max).findings
              .map { |finding| [finding.line, finding.text] }
          end

          let(:past) { [[10, 'steps 3 > 2, cut 1 or split the section']] }

          it 'reports the first step past the limit of a section' do
            expect(findings(2)).to eq(past)
          end

          it 'gives no finding at the limit of a section' do
            expect(findings(3)).to eq([])
          end

          context 'with five steps of a section' do
            let(:groups) { [[step(6), step(7), step(9), step(11), step(14)]] }
            let(:fourth) { [[11, 'steps 5 > 3, cut 2 or split the section']] }

            it 'reports the fourth of five steps past a limit of 3' do
              expect(findings(3)).to eq(fourth)
            end
          end

          context 'with two sections past the limit' do
            let(:advice) { 'steps 3 > 2, cut 1 or split the section' }
            let(:groups) do
              [[step(6), step(8), step(10)], [step(14), step(16), step(18)]]
            end

            it 'reports the first step past the limit of each section' do
              expect(findings(2)).to eq([[10, advice], [18, advice]])
            end
          end

          it 'gives no region for a step finding' do
            expect(regions).to eq([nil])
          end
        end
      end
    end
  end
end
