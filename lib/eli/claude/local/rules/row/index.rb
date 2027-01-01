require_relative '../check'
module Eli
  module Claude
    module Local
      module Rules
        module Row
          class Index < Check
            ID = 'local/index'.freeze
            ABSOLUTE = %r{\A/.*\.md\z}
            FORM = 'row must be "- <fork name>: <abs path>"'.freeze
            PATH = 'must be a full .md path, from / and not ~'.freeze
            RULE = '- Each "## Locals" row is ' \
                   '"- <fork name>: <absolute path to an .md>".'

            def offenses(rows)
              found = rows.select { |row| row.ruled? && row.owner == LOCALS }
              found.filter_map do |row|
                text = message(row)
                offense(row, text) if text
              end
            end

            private

            def message(row)
              return FORM unless row.text.include?(': ')

              PATH unless ABSOLUTE.match?(value(row))
            end

            def value(row)
              row.text[(row.text.rindex(': ') + 2)..]
            end
          end
        end
      end
    end
  end
end
