module Eli
  module Claude
    module Local
      module Rules
        module Row
          RSpec.describe List do
            subject(:checker) { described_class.new(texts, file) }

            let(:texts) { Object.new }
            let(:file) { nil }
            let(:line) { 3 }
            let(:owner) { '## Plans' }
            let(:block) { true }
            let(:item) { false }
            let(:row) { Object.new }
            let(:rows) { [row] }
            let(:offenses) do
              checker.offenses(rows).map(&:to_a)
            end
            let(:words) { '"Plans" is a list, this line is not an item' }
            let(:flag) { [line, 'local/list', words] }
            let(:rule) { '- A line in a list section is an item.' }

            it('gives its rule') { expect(described_class.rule).to eq(rule) }

            before do
              stub(texts).bulleted { { '## Todo' => {}, '## Plans' => {} } }
              stub(row).line { line }
              stub(row).owner { owner }
              stub(row).block { block }
              stub(row).item { item }
            end

            context 'with a paragraph under plans' do
              it('flags it at its line') { expect(offenses).to eq([flag]) }
            end

            context 'with a nested item under plans' do
              let(:item) { true }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a paragraph under todo' do
              let(:owner) { '## Todo' }
              let(:words) { '"Todo" is a list, this line is not an item' }

              it('flags it at its line') { expect(offenses).to eq([flag]) }
            end

            context 'with a paragraph under riley' do
              let(:owner) { '## Riley' }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a paragraph before any heading' do
              let(:owner) { nil }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a row that is not a block' do
              let(:block) { false }

              it('leaves it') { expect(offenses).to eq([]) }
            end
          end
        end
      end
    end
  end
end
