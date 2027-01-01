require_relative 'check'
module Eli
  module Claude
    module Local
      module Rules
        class Cap < Check
          ID = 'local/cap'.freeze

          WORDS = {
            '## Locals' => 'locals',
            '## Todo' => 'todos',
            '## Plans' => 'plans',
            '## Cards' => 'cards',
            '## Rules' => 'rules'
          }.freeze

          def self.rule(texts)
            sentences = texts.bulleted.map do |owner, bullets|
              name = owner.delete_prefix('## ')
              "#{name} has #{bullets['max']} rows or fewer."
            end
            "- #{sentences.join(' ')}"
          end

          def offenses(rows)
            @template.bulleted.filter_map do |owner, bullets|
              max = bullets['max']
              row = max && rows.select { |r| r.owner == owner && r.ruled? }[max]
              offense(row, "over #{max} #{word(owner)}") if row
            end
          end

          private

          def word(owner)
            WORDS[owner]
          end
        end
      end
    end
  end
end
