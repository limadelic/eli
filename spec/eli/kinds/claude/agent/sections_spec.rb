require_relative '../../../../spec_helper'

module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Sections do
          let(:body) { Object.new }
          let(:heads) { [head(1), head(2), head(7)] }
          let(:want) { [[7, 'sections 3 > 2']] }

          before do
            stub(body).headings { heads }
          end

          def head(line)
            Object.new.tap { |node| stub(node).line { line } }
          end

          def faults(max)
            described_class.new(body, max).faults
              .map { |fault| [fault.line, fault.text] }
          end

          it 'reports the third of three headings' do
            expect(faults(2)).to eq(want)
          end

          context 'with two headings at a limit of 2' do
            let(:heads) { [head(1), head(2)] }

            it('gives no fault at the limit') { expect(faults(2)).to eq([]) }
          end

          context 'with one heading at a limit of 0' do
            let(:heads) { [head(1)] }
            let(:want) { [[1, 'sections 1 > 0']] }

            it 'reports the one heading past 0' do
              expect(faults(0)).to eq(want)
            end
          end
        end
      end
    end
  end
end
