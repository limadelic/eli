require_relative '../check'
module Eli
  module Claude
    module Local
      module Rules
        module Row
          class Bullet < Check
            ID = 'bullet'.freeze

            def offenses(rows)
              rows.filter_map do |row|
                limit = @template.bulleted[row.owner]
                next unless limit && row.mark != limit['mark']

                offense(row, "#{row.mark} must be #{limit['mark']}")
              end
            end
          end
        end
      end
    end
  end
end
