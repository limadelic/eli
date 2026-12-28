module Eli
  module Local
    module Checks
      class Role < Check
        ID = 'local/role'.freeze
        RULE = '- Only an idol or core local has a role line, ' \
               'and it must have one (eli local role).'

        def self.rule(_rules = nil) = RULE

        def id = ID

        def hits(rows)
          found = lines(rows, 'role')
          found.map { |row| hit(row, 'a role line needs eli local role') }
        end
      end
    end
  end
end
