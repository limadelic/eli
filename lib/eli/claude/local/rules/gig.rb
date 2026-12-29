require_relative 'check'
module Eli
  module Claude
    module Local
      module Rules
        class Gig < Check
          ID = 'local/gig'.freeze
          RULE = '- An idol or core local has a gig line, ' \
                 'a solo may, a fork never (eli local gig needs one).'

          def findings(rows)
            return [] unless @kind == 'fork'

            lines(rows, 'gig').map { |row| finding(row, 'a fork has no gig') }
          end
        end
      end
    end
  end
end
