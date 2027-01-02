require_relative 'check'
module Eli
  module Claude
    module Local
      module Rules
        class Role < Check
          ID = 'local/role'.freeze
          RULE = '- Only an idol or core local has a role line, ' \
                 'and it must have one (eli local role).'
          MSG = 'only an idol or core has a role line, ' \
                'check it with eli local role'.freeze

          def offenses(rows)
            found = lines(rows, 'role')
            found.map { |row| offense(row, MSG) }
          end
        end
      end
    end
  end
end
