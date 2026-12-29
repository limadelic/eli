require_relative 'check'
require_relative '../key'
module Eli
  module Claude
    module Local
      module Rules
        class Nodate < Check
          DATED = Key::DATED
          ID = 'local/nodate'.freeze
          RULE = '- A ruling has no date.'

          KEYED = 'key has a date, use "- <key>: <words>"'.freeze

          def findings(rows)
            rulings(rows).flat_map do |row|
              lines(row).map { |text| finding(row, text) }
            end
          end

          def message(_row)
            'has a date, cut it'
          end

          private

          def lines(row)
            found = []
            found << KEYED if Key.dated?(folded(row))
            found << message(row) if DATED.match?(Key.body(folded(row)))
            found
          end
        end
      end
    end
  end
end
