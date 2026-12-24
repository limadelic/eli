module Eli
  module Local
    module Checks
      class Cap < Check
        ID = 'local/cap'.freeze
        WORDS = { '## Todo' => 'todos', '## Rules' => 'rules' }.freeze

        def hits(rows)
          @rules.bulleted.filter_map do |owner, bullets|
            max = bullets['max']
            row = max && rows.select { |r| r.owner == owner && r.ruled? }[max]
            hit(row, "over #{max} #{WORDS[owner]}") if row
          end
        end
      end
    end
  end
end
