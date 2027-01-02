require_relative 'check'
module Eli
  module Claude
    module Local
      module Rules
        class Gig < Check
          ID = 'local/gig'.freeze
          RULE = '- An idol or core local has a gig line, ' \
                 'a solo may, a fork never (eli local gig needs one).'

          def offenses(rows)
            return [] unless @file == 'fork'

            lines(rows, 'gig').map do |row|
              offense(row, 'a fork has no gig line, cut it')
            end
          end
        end
      end
    end
  end
end
