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
            groups = texts.bulleted.group_by { |_, bullets| bullets['max'] }
            "- #{groups.map { |max, pairs| sentence(pairs, max) }.join(' ')}"
          end

          def self.sentence(pairs, max)
            names = pairs.map { |owner, _| owner.delete_prefix('## ') }
            verb = names.one? ? 'has' : 'have'
            "#{listed(names)} #{verb} #{max} rows or fewer."
          end

          def self.listed(names)
            return names.first if names.one?

            "#{names[0...-1].join(', ')} and #{names.last}"
          end

          def offenses(rows)
            @template.bulleted.filter_map do |owner, bullets|
              max = bullets['max']
              row = max && counted(rows, owner)[max]
              offense(row, "over #{max} #{word(owner)}") if row
            end
          end

          private

          def counted(rows, owner)
            rows.select do |row|
              row.owner == owner && row.ruled? && !%w[* +].include?(row.mark)
            end
          end

          def word(owner)
            WORDS[owner]
          end
        end
      end
    end
  end
end
