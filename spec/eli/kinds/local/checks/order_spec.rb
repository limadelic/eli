require_relative '../../../../support/headings'

module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Order do
          include_context 'with headings'

          def pairs(texts)
            described_class.new(sections, 'core').pairs(rows(*texts))
          end

          {
            'leaves all six in order' => [
              [
                '## Locals', '## Riley', '## Todo',
                '## Plans', '## Cards', '## Rules'
              ],
              []
            ],
            'flags todo before riley' => [
              ['## Todo', '## Riley'],
              [[2, '"## Riley" must be before "## Todo"']]
            ],
            'flags riley before locals' => [
              ['## Riley', '## Locals'],
              [[2, '"## Locals" must be the first section']]
            ],
            'flags locals after a title and riley' => [
              ['# mars', '## Riley', '## Locals'],
              [[3, '"## Locals" must be the first section']]
            ],
            'flags rules before cards' => [
              ['## Rules', '## Cards'],
              [[2, '"## Cards" must be before "## Rules"']]
            ],
            'leaves riley, plans, cards and rules' => [
              ['## Riley', '## Plans', '## Cards', '## Rules'],
              []
            ],
            'leaves rules alone' => [['## Rules'], []],
            'leaves a second riley to once' =>
              [['## Riley', '## Todo', '## Riley'], []],
            'flags two lines that both name rules' => [
              ['## Rules', '## Todo', '## Riley'],
              [
                [2, '"## Todo" must be before "## Rules"'],
                [3, '"## Riley" must be before "## Rules"']
              ]
            ],
            'leaves an unknown heading' => [['## Mars'], []],
            'leaves a title and blank lines between sections' => [
              [
                '# mars', '', '## Locals', '', '', '## Riley', '', '',
                '## Rules'
              ],
              []
            ],
            'leaves no headings' => [[], []]
          }.each do |title, (texts, found)|
            it(title) { expect(pairs(texts)).to eq(found) }
          end

          def shown_pairs
            heads = [
              row('## Rules', 1, shown: '## Ru les'),
              row('## Todo', 2, shown: '## To do')
            ]
            described_class.new(sections, 'core').pairs(heads)
          end

          let(:wanted) { [[2, '"## To do" must be before "## Ru les"']] }
          it 'shows the shown text of both headings' do
            expect(shown_pairs).to eq(wanted)
          end

          describe 'fork' do
            def pairs(texts)
              described_class.new(sections, 'fork').pairs(rows(*texts))
            end

            {
              'leaves riley and plans' => [['## Riley', '## Plans'], []],
              'leaves riley, plans, cards, todo and rules' => [
                ['## Riley', '## Plans', '## Cards', '## Todo', '## Rules'],
                []
              ],
              'leaves riley, cards, todo and rules' => [
                ['## Riley', '## Cards', '## Todo', '## Rules'],
                []
              ],
              'leaves riley, plans, todo and rules' => [
                ['## Riley', '## Plans', '## Todo', '## Rules'],
                []
              ],
              'leaves riley, todo and rules' =>
                [['## Riley', '## Todo', '## Rules'], []],
              'flags cards after todo' => [
                ['Todo', 'Cards'].map { |name| "## #{name}" },
                [[2, '"## Cards" must be before "## Todo"']]
              ],
              'flags todo after rules' => [
                ['## Rules', '## Todo'],
                [[2, '"## Todo" must be before "## Rules"']]
              ],
              'leaves todo and riley' => [['## Todo', '## Riley'], []],
              'leaves todo and plans' => [['## Todo', '## Plans'], []],
              'leaves a title and riley' => [['# mars', '## Riley'], []]
            }.each do |title, (texts, found)|
              it(title) { expect(pairs(texts)).to eq(found) }
            end
          end
        end
      end
    end
  end
end
