module Eli
  module Local
    module Checks
      class Role < Check
        ID = 'local/role'.freeze

        def hits(rows)
          found = lines(rows, 'role')
          found.map { |row| hit(row, 'only an idol or core has a role') }
        end
      end
    end
  end
end
