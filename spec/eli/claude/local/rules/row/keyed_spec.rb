module Eli
  module Claude
    module Local
      module Rules
        module Row
          RSpec.describe Keyed do
            subject(:checker) { described_class.new(texts, file) }

            let(:texts) { Object.new }
            let(:file) { nil }
            let(:line) { 3 }
            let(:owner) { '## Rules' }
            let(:text) { '- moon: main lane' }
            let(:block) { nil }
            let(:item) { nil }
            let(:row) { Object.new }
            let(:second) { Object.new }
            let(:rows) { [row] }
            let(:offenses) do
              checker.offenses(rows).map(&:to_a)
            end
            let(:flag) { [line, 'local/keyed', 'must be "- <key>: <words>"'] }
            let(:rule) do
              '- Each ruling is one line: "- <key>: <clean words>".'
            end

            it('gives its rule') { expect(described_class.rule).to eq(rule) }

            before do
              stub(row).line { line }
              stub(row).text { text }
              stub(row).owner { owner }
              stub(row).block { block }
              stub(row).item { item }
              stub(row).ruled? { !block }
              stub(second).line { 5 }
              stub(second).text { '' }
              stub(second).owner { owner }
              stub(second).block { true }
              stub(second).item { item }
              stub(second).ruled? { false }
            end

            context 'with a row that has a key' do
              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a row under a single hash locals heading' do
              let(:owner) { '# Locals' }
              let(:text) { '- main lane here' }

              it('flags it at its line') { expect(offenses).to eq([flag]) }
            end

            {
              'no key' => '- moon main lane',
              'a dash' => '-',
              'a dash and a space' => '- ',
              'a colon and no words' => '- error exit:',
              'a colon and no date' => '- a:b: words'
            }.each do |name, value|
              context "with a row that has #{name}" do
                let(:text) { value }

                it('flags it at its line') { expect(offenses).to eq([flag]) }
              end
            end

            context 'with a riley quote in riley' do
              let(:owner) { '## Riley' }
              let(:text) { '- "Get ready."' }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a riley quote with a line separator' do
              let(:owner) { '## Riley' }
              let(:text) { "- \"say\u2028it clean\"" }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a riley quote in rules' do
              let(:text) { '- "Get ready."' }

              it('flags it') { expect(offenses).to eq([flag]) }
            end

            context 'with a riley row that is an empty quote' do
              let(:owner) { '## Riley' }
              let(:text) { '- ""' }

              it('flags it') { expect(offenses).to eq([flag]) }
            end

            context 'with a riley row that ends after the quote' do
              let(:owner) { '## Riley' }
              let(:text) { '- "Get ready."x' }

              it('flags it') { expect(offenses).to eq([flag]) }
            end

            context 'with a nested item under todo' do
              let(:owner) { '## Todo' }
              let(:text) { '' }
              let(:block) { true }
              let(:item) { true }

              it('flags it') { expect(offenses).to eq([flag]) }
            end

            context 'with a nested item under todo in a fork' do
              let(:file) { 'fork' }
              let(:owner) { '## Todo' }
              let(:text) { '' }
              let(:block) { true }
              let(:item) { true }

              it('flags it') { expect(offenses).to eq([flag]) }
            end

            context 'with a block that is not an item under todo' do
              let(:owner) { '## Todo' }
              let(:text) { '' }
              let(:block) { true }

              it('leaves it to list') { expect(offenses).to eq([]) }
            end

            context 'with a nested item under rules' do
              let(:text) { '' }
              let(:block) { true }
              let(:item) { true }

              it('flags it') { expect(offenses).to eq([flag]) }
            end

            context 'with a block that is not an item under rules' do
              let(:text) { '' }
              let(:block) { true }

              it('leaves it to list') { expect(offenses).to eq([]) }
            end

            context 'with a nested item under plans in a fork' do
              let(:file) { 'fork' }
              let(:owner) { '## Plans' }
              let(:text) { '' }
              let(:block) { true }
              let(:item) { true }

              it('flags it') { expect(offenses).to eq([flag]) }
            end

            context 'with a block under plans in a core' do
              let(:owner) { '## Plans' }
              let(:text) { '' }
              let(:block) { true }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a block under riley' do
              let(:owner) { '## Riley' }
              let(:text) { '' }
              let(:block) { true }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a block under a section that is not known' do
              let(:owner) { '## Mars' }
              let(:text) { '' }
              let(:block) { true }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with a block before any heading' do
              let(:owner) { nil }
              let(:text) { '' }
              let(:block) { true }

              it('leaves it') { expect(offenses).to eq([]) }
            end

            context 'with two nested items under todo' do
              let(:owner) { '## Todo' }
              let(:text) { '' }
              let(:block) { true }
              let(:item) { true }
              let(:rows) { [row, second] }

              it('flags each at its line') do
                expect(offenses.map(&:first)).to eq([3, 5])
              end
            end
          end
        end
      end
    end
  end
end
