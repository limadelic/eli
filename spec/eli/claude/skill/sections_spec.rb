require_relative '../../../spec_helper'

module Eli
  module Claude
    module Skill
      RSpec.describe Sections do
        let(:body) { Object.new }
        let(:heads) { [head(1), head(2), head(7)] }
        let(:want) { [[7, 'sections 3 > 2, cut or merge 1']] }

        before do
          stub(body).headings { heads }
        end

        def head(line)
          Object.new.tap { |node| stub(node).line { line } }
        end

        def findings(max)
          described_class.new(body, max).findings
            .map { |finding| [finding.line, finding.text] }
        end

        it 'reports the third of three headings' do
          expect(findings(2)).to eq(want)
        end

        context 'with two headings at a limit of 2' do
          let(:heads) { [head(1), head(2)] }

          it('gives nothing at the limit') { expect(findings(2)).to eq([]) }
        end

        context 'with one heading at a limit of 0' do
          let(:heads) { [head(1)] }
          let(:want) { [[1, 'sections 1 > 0, cut or merge 1']] }

          it 'reports the one heading past 0' do
            expect(findings(0)).to eq(want)
          end
        end
      end
    end
  end
end
