require_relative '../../../../support/headings'

module Eli
  module Claude
    module Local
      module Rules
        RSpec.describe Shape do
          include_context 'with headings'

          fork = '"## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"'
          core = %("## Locals", #{fork})
          single = '"# Locals" is not a section, use "## Locals"'

          let(:texts) do
            Object.new.tap { |found| stub(found).sections { sections } }
          end

          let(:order) { [] }
          let(:once) { [] }
          let(:forked) { [] }

          before do
            %w[core fork].each { |file| judges(file, order:, once:, forked:) }
          end

          def judges(file, order:, once:, forked:)
            judge(Order, [sections, file], order)
            judge(Once, [sections, file], once)
            judge(Fork, [sections], forked)
          end

          def judge(type, given, found)
            pairs = Object.new
            stub(pairs).pairs do |heads|
              heads.all?(&:heading?) ? found : [[0, 'row']]
            end
            stub(type).new(*given) { pairs }
          end

          def offenses(file, list)
            described_class.new(texts, file).offenses(list)
              .map(&:to_a)
          end

          def flag(message)
            [[1, 'local/shape', message]]
          end

          def shown_found(text, shown)
            offenses('core', [row(text, 1, shown:)])
          end

          {
            'flags a heading that is not a section' => [
              ['## Zebra'],
              [[1, 'local/shape', '"## Zebra" is not a section, see eli rules']]
            ],
            'flags a single hash locals heading' => [
              ['# Locals'],
              [[1, 'local/shape', single]]
            ],
            'flags a single hash locals heading over a row' => [
              ['# Locals', '', '- main lane here'],
              [[1, 'local/shape', single]]
            ],
            'leaves a title above rules' => [['# Mars', '## Rules'], []],
            'flags a title lower down' => [
              ['some text', '# Moon', '## Rules', '- kld: say it'],
              [[2, 'local/shape', '"# Moon" is not a section, see eli rules']]
            ],
            'flags a second title' => [
              ['# mars', '# sol', '## Rules', '- kld: say it'],
              [[2, 'local/shape', '"# sol" is not a section, see eli rules']]
            ],
            'flags a title after rules' => [
              ['## Rules', '- kld: say it', '', '# sol'],
              [[4, 'local/shape', '"# sol" is not a section, see eli rules']]
            ],
            'flags a row under no section once' => [
              ['- mars: moon', '- sol: moon'],
              [[1, 'local/shape', "row is under no section, use #{core}"]]
            ],
            'flags a row under a title' => [
              ['# mars', '- sol: moon'],
              [[2, 'local/shape', "row is under no section, use #{core}"]]
            ],
            'leaves rules with a row' => [['## Rules', '- kld: say it'], []],
            'leaves all six sections in order' => [
              [
                '## Locals', '## Riley', '## Todo',
                '## Plans', '## Cards', '## Rules'
              ],
              []
            ],
            'leaves riley, plans, cards and rules' => [
              ['## Riley', '## Plans', '## Cards', '## Rules'],
              []
            ],
            'leaves a title and blank lines above rules' => [
              ['', '', '# Mars', '## Rules', '- kld: say it'],
              []
            ],
            'leaves a title with all sections and rows' => [
              [
                '# mars', '', '## Locals', '- pluto: /x', '', '## Riley',
                '- "go"',
                '', '## Rules', '- kld: say it'
              ],
              []
            ],
            'leaves an empty list' => [[], []],
            'flags a hash locals above a real one' => [
              ['# Locals', '- pluto: /x', '', '## Locals', '- nova: /x'],
              [[1, 'local/shape', single]]
            ]
          }.each do |title, (texts, found)|
            it(title) { expect(offenses('core', rows(*texts))).to eq(found) }
          end

          {
            'leaves an unknown heading in a fork' => [['## Zebra'], []],
            'flags a row under no section in a fork' => [
              ['- mars: moon'],
              [[1, 'local/shape', "row is under no section, use #{fork}"]]
            ],
            'leaves riley, a row, plans, cards, todo and rules' => [
              [
                '## Riley', '- "go"', '', '## Plans', '## Cards', '## Todo',
                '## Rules', '- kld: say it'
              ],
              []
            ],
            'leaves riley and plans' => [['## Riley', '## Plans'], []],
            'leaves riley, plans, todo and rules' => [
              ['## Riley', '## Plans', '## Todo', '## Rules'],
              []
            ],
            'leaves riley, plans, cards, todo and rules' => [
              ['## Riley', '## Plans', '## Cards', '## Todo', '## Rules'],
              []
            ],
            'leaves riley, cards, todo and rules' => [
              ['## Riley', '## Cards', '## Todo', '## Rules'],
              []
            ],
            'leaves riley, todo and rules' => [
              ['## Riley', '## Todo', '## Rules'], []
            ],
            'leaves a title, riley and a row' => [
              ['# mars', '## Riley', '- "go"'], []
            ]
          }.each do |title, (texts, found)|
            it(title) { expect(offenses('fork', rows(*texts))).to eq(found) }
          end

          {
            'shows a bare hash head' => [
              '##', '##', '"##" is not a section, see eli rules'
            ],
            'shows markup as written' => [
              '##', '## *Todo*', '"## *Todo*" is not a section, see eli rules'
            ],
            'shows a line break as a space' => [
              "## To\u2028do", '## To do',
              '"## To do" is not a section, see eli rules'
            ]
          }.each do |title, (text, shown, message)|
            it(title) do
              expect(shown_found(text, shown)).to eq(flag(message))
            end
          end

          context 'with an order pair' do
            let(:order) { [[2, 'late']] }
            let(:found) { offenses('core', rows('## Rules')) }

            it 'gives the order pair as an offense' do
              expect(found).to eq([[2, 'local/shape', 'late']])
            end
          end

          context 'with a once pair' do
            let(:once) { [[2, 'late']] }
            let(:found) { offenses('core', rows('## Rules')) }

            it 'gives the once pair as an offense' do
              expect(found).to eq([[2, 'local/shape', 'late']])
            end
          end

          context 'with a fork pair' do
            let(:forked) { [[2, 'late']] }
            let(:found) { offenses('fork', rows('## Rules')) }

            it 'gives the fork pair as an offense' do
              expect(found).to eq([[2, 'local/shape', 'late']])
            end
          end

          context 'with a fork pair in a core' do
            let(:forked) { [[2, 'late']] }

            it 'leaves the fork pair out of a core' do
              expect(offenses('core', rows('## Rules'))).to eq([])
            end
          end
        end
      end
    end
  end
end
