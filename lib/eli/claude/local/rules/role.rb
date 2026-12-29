require_relative 'check'
module Eli
  module Claude
    module Local
      module Rules
        class Role < Check
          ID = 'local/role'.freeze
          RULE = '- Only an idol or core local has a role line, ' \
                 'and it must have one (eli local role).'

          def offenses(rows)
            found = lines(rows, 'role')
            found.map { |row| offense(row, 'a role line needs eli local role') }
          end
        end
      end
    end
  end
end
