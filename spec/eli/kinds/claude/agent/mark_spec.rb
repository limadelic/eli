require_relative '../../../../spec_helper'

module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Mark do
          let(:body) { Object.new }
          let(:steps) { [step(6, '1.')] }
          let(:wanted) { '+' }
          let(:want) { [[6, 'bullet 1. must be +']] }

          before do
            stub(body).steps { steps }
          end

          def step(line, mark, kind = :item)
            Object.new.tap do |node|
              stub(node).line { line }
              stub(node).mark { mark }
              stub(node).kind { kind }
            end
          end

          def faults
            described_class.new(body, wanted).faults
              .map { |fault| [fault.line, fault.text] }
          end

          def regions
            described_class.new(body, wanted).faults.map(&:region)
          end

          it 'reports a step with the wrong marker' do
            expect(faults).to eq(want)
          end

          it 'gives no region to a bullet fault' do
            expect(regions).to eq([nil])
          end

          context 'with a star step under a plus mark' do
            let(:steps) { [step(6, '*')] }
            let(:want) { [[6, 'bullet * must be +']] }

            it('reports a star step') { expect(faults).to eq(want) }
          end

          context 'with a plus step under a star mark' do
            let(:steps) { [step(6, '+')] }
            let(:wanted) { '*' }
            let(:want) { [[6, 'bullet + must be *']] }

            it('reports a plus step') { expect(faults).to eq(want) }
          end

          context 'with a star step and a dash step under a star mark' do
            let(:steps) { [step(6, '*'), step(7, '-')] }
            let(:wanted) { '*' }
            let(:want) { [[7, 'bullet - must be *']] }

            it('reports only the dash step') { expect(faults).to eq(want) }
          end

          context 'with a numbered step and a star step under a plus mark' do
            let(:steps) { [step(6, '1.'), step(7, '*')] }
            let(:want) do
              [[6, 'bullet 1. must be +'], [7, 'bullet * must be +']]
            end

            it 'reports each step with a wrong mark' do
              expect(faults).to eq(want)
            end
          end

          context 'with a paragraph step' do
            let(:steps) { [step(6, nil, :para)] }
            let(:want) { [] }

            it('ignores a paragraph step') { expect(faults).to eq(want) }
          end

          context 'with a dash step under a dash mark' do
            let(:steps) { [step(6, '-')] }
            let(:wanted) { '-' }
            let(:want) { [] }

            it('gives no fault for a dash step') { expect(faults).to eq(want) }
          end
        end
      end
    end
  end
end
