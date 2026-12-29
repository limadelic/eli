require_relative '../check'
module Eli
  module Claude
    module Local
      module Rules
        module Row
          class Keyed < Check
            ID = 'local/keyed'.freeze
            RULE = '- Each ruling is one line: "- <key>: <clean words>".'
            QUOTE = /\A- ".+"\z/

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
                (@file == 'fork' && row.owner == PLANS)
            end

            def quoted?(row)
              row.owner == RILEY && QUOTE.match?(row.text)
            end
          end
        end
      end
    end
  end
end
