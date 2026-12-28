module Eli
  module Local
    module Checks
      module Row
        def self.bullet = Bullet

        class Bullet < Check
          ID = 'bullet'.freeze

          def id = ID

          def hits(rows)
            rows.filter_map do |row|
              limit = @rules.bulleted[row.owner]
              next unless limit && row.mark != limit['mark']

              hit(row, "#{row.mark} must be #{limit['mark']}")
            end
          end
        end
      end
    end
  end
end
