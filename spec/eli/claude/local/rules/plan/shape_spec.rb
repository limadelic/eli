require_relative '../../../../../support/headings'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          RSpec.describe Shape do
            include_context 'with headings'

            before do
              stub(Outline).path { 'plan.yml' }
              stub(described_class::Template)
                .sections('plan.yml') { ['Why', 'Steps', 'Done'] }
            end

            def findings(texts)
              found = described_class.new(nil).findings(rows(*texts))
              found.map(&:to_a)
            end

            unknown = '"## Mars" is not a section, ' \
                      'use "## Why", "## Steps" or "## Done"'

            {
              'leaves why, steps and done' => [
                ['## Why', '- a', '## Steps', '- [ ] b', '## Done', '- c'],
                []
              ],
              'leaves a title above the sections' => [
                [
                  '# cut', '', '## Why', '- a', '## Steps', '- [ ] b',
                  '## Done', '- c'
                ],
                []
              ],
              'flags a missing steps at line 1' => [
                ['## Why', '- a', '## Done', '- c'],
                [[1, 'plan/shape', 'a plan has no "## Steps"']]
              ],
              'flags a section that is not in the plan' => [
                [
                  '## Why', '- a', '## Mars', '## Steps', '- [ ] b',
                  '## Done', '- c'
                ],
                [[3, 'plan/shape', unknown]]
              ],
              'flags steps before why' => [
                ['## Steps', '- [ ] b', '## Why', '- a', '## Done', '- c'],
                [[3, 'plan/shape', '"## Why" must be before "## Steps"']]
              ],
              'flags why used two times' => [
                [
                  '## Why', '- a', '## Steps', '- [ ] b', '## Why',
                  '## Done', '- d'
                ],
                [[5, 'plan/shape', '"## Why" is already at line 1']]
              ],
              'leaves a section with a star bullet' => [
                ['## Why', '- a', '## Steps', '* b', '## Done', '- c'],
                []
              ],
              'flags an empty steps' => [
                ['## Why', '- a', '## Steps', '## Done', '- c'],
                [[3, 'plan/shape', '"## Steps" is empty']]
              ]
            }.each do |title, (texts, found)|
              it(title) { expect(findings(texts)).to eq(found) }
            end
          end
        end
      end
    end
  end
end
