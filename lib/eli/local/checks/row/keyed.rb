module Eli
  module Local
    module Checks
      module Row
        def self.keyed = Keyed

        class Keyed < Check
          ID = 'local/keyed'.freeze
          RULE = '- Each ruling is one line: "- <key>: <clean words>".'
          QUOTE = /\A- ".+"\z/

          def self.rule(_rules = nil) = RULE

          def id = ID

          def wide? = true

          def flag?(row)
            Key.of(row.text).nil? && !quoted?(row)
          end

          def message(_row)
            'must be "- <key>: <words>"'
          end

          private

          def rulings(rows)
            super + rows.select { |row| row.block && checked?(row) }
          end

          def checked?(row)
            [TODO, RULES].include?(row.owner) ||
              (@kind == 'fork' && row.owner == PLANS)
          end

          def quoted?(row)
            row.owner == RILEY && QUOTE.match?(row.text)
          end
        end
      end
    end
  end
end
