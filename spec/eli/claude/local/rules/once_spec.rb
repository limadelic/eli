require_relative '../../../../support/headings'

module Eli
  module Claude
    module Local
      module Rules
        RSpec.describe Once do
          include_context 'with headings'

          def pairs(texts)
            described_class.new(sections, 'core').pairs(rows(*texts))
          end

          {
            'flags todo used twice' => [
              ['## Todo', '## Todo'],
              [[2, '"## Todo" is already at line 1']]
            ],
            'flags locals used again after blank lines' => [
              ['## Locals', '', '', '## Locals'],
              [[4, '"## Locals" is already at line 1']]
            ],
            'flags a third use as well' => [
              ['## Todo', '## Todo', '## Todo'],
              [
                [2, '"## Todo" is already at line 1'],
                [3, '"## Todo" is already at line 1']
              ]
            ],
            'leaves two unknown headings' => [['## Mars', '## Mars'], []],
            'leaves each section one time' => [
              [
                '## Locals', '## Riley', '## Todo',
                '## Plans', '## Cards', '## Rules'
              ],
              []
            ],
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
            heads = [row('## Todo', 1), row('## Todo', 2, shown: '## To do')]
            described_class.new(sections, 'core').pairs(heads)
          end

          it 'shows the shown text of a repeat' do
            expect(shown_pairs).to eq([[2, '"## To do" is already at line 1']])
          end

          describe 'fork' do
            def pairs(texts)
              described_class.new(sections, 'fork').pairs(rows(*texts))
            end

            {
              'leaves riley and plans' => [['## Riley', '## Plans'], []],
              'leaves riley, plans, todo and rules' => [
                ['## Riley', '## Plans', '## Todo', '## Rules'],
                []
              ],
              'leaves riley, cards, todo and rules' => [
                ['## Riley', '## Cards', '## Todo', '## Rules'],
                []
              ],
              'leaves riley, todo and rules' => [
                ['## Riley', '## Todo', '## Rules'],
                []
              ],
              'flags rules used again in a fork' => [
                ['## Riley', '', '', '## Rules', '', '', '## Rules'],
                [[7, '"## Rules" is already at line 4']]
              ],
              'leaves locals used two times in a fork' => [
                ['## Locals', '## Locals'],
                []
              ],
              'leaves each fork section one time' => [
                ['## Riley', '## Plans', '## Cards', '## Todo', '## Rules'],
                []
              ],
              'leaves a title and riley in a fork' =>
                [['# mars', '## Riley'], []]
            }.each do |title, (texts, found)|
              it(title) { expect(pairs(texts)).to eq(found) }
            end
          end
        end
      end
    end
  end
end
