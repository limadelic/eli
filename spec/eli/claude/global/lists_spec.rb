module Eli
  module Claude
    module Global
      RSpec.describe Lists do
        subject(:findings) do
          described_class.new(lines, template).findings.map do |finding|
            [finding.line, finding.region, finding.text]
          end
        end

        let(:template) do
          Object.new.tap do |tpl|
            stub(tpl).own? { |name, _| names.include?(name) }
          end
        end
        let(:names) { ['Mars'] }
        let(:want) { [] }
        let(:flag) { 'Mars is a list, this line is not an item' }

        context 'with a paragraph under a list' do
          let(:lines) { ['# Mars', '', 'A paragraph.'] }
          let(:want) { [[3, nil, flag]] }

          it('flags it at its line') { expect(findings).to eq(want) }
        end

        context 'with a paragraph under a region without bullets' do
          let(:names) { [] }
          let(:lines) { ['# Mars', '', 'A paragraph.'] }

          it('leaves it') { expect(findings).to eq(want) }
        end

        context 'with a paragraph before any heading' do
          let(:lines) { ['A paragraph.', '# Mars'] }

          it('leaves it') { expect(findings).to eq(want) }
        end

        context 'with a paragraph under an item' do
          let(:lines) { ['# Mars', '- a', 'b'] }

          it('leaves it as part of the item') { expect(findings).to eq(want) }
        end

        context 'with a paragraph under an item after a blank line' do
          let(:lines) { ['# Mars', '- a', '', 'A paragraph.'] }
          let(:want) { [[4, nil, flag]] }

          it('flags it at its line') { expect(findings).to eq(want) }
        end

        context 'with an indented paragraph in an item' do
          let(:lines) { ['# Mars', '- a', '', '  more'] }
          let(:want) { [[4, nil, flag]] }

          it('flags it at its line') { expect(findings).to eq(want) }
        end

        context 'with a nested item' do
          let(:lines) { ['# Mars', '- a', '  - b'] }

          it('leaves it') { expect(findings).to eq(want) }
        end

        context 'with a code block' do
          let(:lines) { ['# Mars', '```', 'x', '```'] }
          let(:want) { [[2, nil, flag]] }

          it('flags it at its first line') { expect(findings).to eq(want) }
        end

        context 'with a quote' do
          let(:lines) { ['# Mars', '', '> x'] }
          let(:want) { [[3, nil, flag]] }

          it('flags it at its line') { expect(findings).to eq(want) }
        end

        context 'with a table' do
          let(:lines) { ['# Mars', '', '| a |', '|---|'] }
          let(:want) { [[3, nil, flag]] }

          it('flags it at its first line') { expect(findings).to eq(want) }
        end

        context 'with two paragraphs' do
          let(:lines) { ['# Mars', '', 'a', '', 'b'] }
          let(:want) { [[3, nil, flag], [5, nil, flag]] }

          it('flags each one') { expect(findings).to eq(want) }
        end

        context 'with only blank lines' do
          let(:lines) { ['# Mars', '', ''] }

          it('leaves them') { expect(findings).to eq(want) }
        end
      end
    end
  end
end
