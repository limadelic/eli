module Eli
  module Kinds
    module Local
      module Checks
        class Gig < Check
          ID = 'local/gig'.freeze
          RULE = '- An idol or core local has a gig line, ' \
                 'a solo may, a fork never (eli local gig needs one).'

          def hits(rows)
            return [] unless @kind == 'fork'

            lines(rows, 'gig').map { |row| hit(row, 'a fork has no gig') }
          end
        end
      end
    end
  end
end
