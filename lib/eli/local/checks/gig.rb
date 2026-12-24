module Eli
  module Local
    module Checks
      class Gig < Check
        ID = 'local/gig'.freeze

        def hits(rows)
          return [] unless @kind == 'fork'

          lines(rows, 'gig').map { |row| hit(row, 'a fork has no gig') }
        end
      end
    end
  end
end
