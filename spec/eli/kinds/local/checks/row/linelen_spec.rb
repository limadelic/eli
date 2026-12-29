module Eli
  module Kinds
    module Local
      module Checks
        module Row
          RSpec.describe Linelen do
            subject(:check) { described_class.new(rules) }

            let(:rules) { Object.new }
            let(:bulleted) do
              {
                '## Todo' => { 'chars' => 200 },
                '## Plans' => { 'chars' => 200 },
                '## Cards' => { 'chars' => 200 },
                '## Rules' => { 'chars' => 200 }
              }
            end
            let(:rule) do
              '- A row in Todo or Plans or Cards or Rules ' \
                'has 200 characters or fewer.'
            end
            let(:item) { row('## Rules', 200) }

            before { stub(rules).bulleted { bulleted } }

            def row(owner, size, line: 2)
              found = Object.new
              { line:, text: '- moon: sol', owner:, size:, ruled?: true }
                .each { |name, value| stub(found, name).returns(value) }
              found
            end

            def found(*rows)
              check.hits(rows).map { |hit| [hit.line, hit.id, hit.text] }
            end

            def flag(line, cut)
              [line, 'local/linelen', "over 200 characters, cut #{cut}"]
            end

            it('gives its rule') do
              expect(described_class.rule(rules)).to eq(rule)
            end

            context 'with a rules row of 200 characters' do
              it('leaves it') { expect(found(item)).to eq([]) }
            end

            context 'with a rules row of 201 characters' do
              let(:item) { row('## Rules', 201, line: 3) }

              it('flags it at its line') do
                expect(found(item)).to eq([flag(3, 1)])
              end
            end

            context 'with a todo row of 201 characters' do
              let(:item) { row('## Todo', 201) }

              it('flags it at its line') do
                expect(found(item)).to eq([flag(2, 1)])
              end
            end

            context 'with a todo row of 200 characters' do
              let(:item) { row('## Todo', 200) }

              it('leaves it') { expect(found(item)).to eq([]) }
            end

            context 'with a riley row of 300 characters' do
              let(:item) { row('## Riley', 300) }

              it('leaves it') { expect(found(item)).to eq([]) }
            end

            context 'with a plans row of 317 characters' do
              let(:item) { row('## Plans', 317, line: 3) }

              it('flags it at its line') do
                expect(found(item)).to eq([flag(3, 117)])
              end
            end

            context 'with a cards row of 201 characters' do
              let(:item) { row('## Cards', 201) }

              it('flags it at its line') do
                expect(found(item)).to eq([flag(2, 1)])
              end
            end

            context 'with a section that has no chars' do
              let(:bulleted) { { '## Rules' => { 'mark' => '-' } } }
              let(:item) { row('## Rules', 300) }

              it('leaves it') { expect(found(item)).to eq([]) }
            end

            context 'with a todo limit of 150 characters' do
              let(:bulleted) { super().merge('## Todo' => { 'chars' => 150 }) }
              let(:rule) do
                '- A row in Todo has 150 characters or fewer. ' \
                  'A row in Plans or Cards or Rules has 200 characters ' \
                  'or fewer.'
              end

              it('states each limit') do
                expect(described_class.rule(rules)).to eq(rule)
              end
            end
          end
        end
      end
    end
  end
end
