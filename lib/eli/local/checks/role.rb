module Eli
  module Local
    module Checks
      class Role < Check
        ID = 'local/role'.freeze
        RULE = '- Only an idol or core local has a role line, ' \
               'and it must have one (eli local role).'

        def hits(rows)
          found = lines(rows, 'role')
          found.map { |row| hit(row, 'only an idol or core has a role') }
        end
      end
    end
  end
end
