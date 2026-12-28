module Eli
  module Local
    module Checks
      def self.cap = Cap

      class Cap < Check
        ID = 'local/cap'.freeze

        def id = ID
        WORDS = {
          '## Todo' => 'todos',
          '## Plans' => 'plans',
          '## Cards' => 'cards',
          '## Rules' => 'rules'
        }.freeze

        def self.rule(rules)
          sentences = rules.bulleted.map do |owner, bullets|
            name = owner.delete_prefix('## ')
            "#{name} has #{bullets['max']} rows or fewer."
          end
          "- #{sentences.join(' ')}"
        end

        def hits(rows)
          @rules.bulleted.filter_map do |owner, bullets|
            max = bullets['max']
            row = max && rows.select { |r| r.owner == owner && r.ruled? }[max]
            hit(row, "over #{max} #{word(owner)}") if row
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
