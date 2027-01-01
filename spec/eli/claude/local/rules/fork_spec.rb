require_relative '../../../../support/headings'

module Eli
  module Claude
    module Local
      module Rules
        RSpec.describe Fork do
          include_context 'with headings'

          def pairs(texts)
            described_class.new(sections).pairs(rows(*texts))
          end

          locked = '"## Locals" is not for a fork, see eli rules local'

          {
            'leaves riley and rules' => [['## Riley', '## Rules'], []],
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
              ['## Riley', '## Todo', '## Rules'], []
            ],
            'leaves a title and riley' => [['# mars', '## Riley'], []],
            'leaves riley, plans, cards, todo and rules' => [
              ['## Riley', '## Plans', '## Cards', '## Todo', '## Rules'],
              []
            ],
            'flags locals in a fork at lines 4 and 7' => [
              ['## Riley', '', '', '## Locals', '', '', '## Locals'],
              [[4, locked], [7, locked]]
            ],
            'flags a lone locals and no riley' => [
              ['## Locals'],
              [[1, locked], [1, 'a fork has no "## Riley"']]
            ],
            'flags a single hash locals heading' => [
              ['## Riley', '', '', '# Locals'],
              [[4, '"# Locals" is not for a fork, see eli rules local']]
            ],
            'flags a heading that is not a section' => [
              ['## Riley', '', '## Mars'],
              [[3, '"## Mars" is not a section, see eli rules local']]
            ],
            'flags locals with blank lines before riley' => [
              ['## Locals', '', '', '## Riley'],
              [[1, locked]]
            ],
            'flags todo before riley' => [
              ['## Todo', '## Riley'],
              [[2, '"## Riley" must be the first section of a fork']]
            ],
            'flags a fork with no riley' =>
              [['## Todo'], [[1, 'a fork has no "## Riley"']]],
            'flags plans not after riley' => [
              ['## Riley', '## Todo', '## Plans'],
              [[3, '"## Plans" must come right after "## Riley"']]
            ],
            'flags locals before riley as the only one' => [
              ['## Locals', '## Riley'],
              [[1, locked]]
            ],
            'flags riley after rules' => [
              ['## Rules', '## Riley'],
              [[2, '"## Riley" must be the first section of a fork']]
            ],
            'leaves riley after cards' => [['## Cards', '## Riley'], []],
            'flags plans as the first heading of a file' => [
              ['## Plans'],
              [
                [1, 'a fork has no "## Riley"'],
                [1, '"## Plans" must come right after "## Riley"']
              ]
            ]
          }.each do |title, (texts, found)|
            it(title) { expect(pairs(texts)).to eq(found) }
          end

          def sans_plans(texts)
            described_class.new(sections - ['## Plans']).pairs(rows(*texts))
          end

          def shown_pairs
            heads = [row('## Riley', 1), row('## Mars', 2, shown: '## Ma rs')]
            described_class.new(sections).pairs(heads)
          end

          it 'leaves plans even when plans is not in sections' do
            expect(sans_plans(['## Riley', '## Plans'])).to eq([])
          end

          let(:wanted) do
            [[2, '"## Ma rs" is not a section, see eli rules local']]
          end

          it 'shows the shown text of a heading' do
            expect(shown_pairs).to eq(wanted)
          end
        end
      end
    end
  end
end
