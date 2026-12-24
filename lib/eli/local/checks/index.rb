module Eli
  module Local
    module Checks
      class Index < Check
        ID = 'local/index'.freeze
        ABSOLUTE = %r{\A/.*\.md\z}
        RULE = 'row must be "- <fork name>: <abs path>"'.freeze

        def hits(rows)
          found = rows.select { |row| row.ruled? && row.owner == LOCALS }
          found.filter_map do |row|
            text = message(row)
            hit(row, text) if text
          end
        end

        private

        def message(row)
          return RULE unless row.text.include?(': ')

          'row is not a path' unless ABSOLUTE.match?(value(row))
        end

        def value(row)
          row.text[(row.text.rindex(': ') + 2)..]
        end
      end
    end
  end
end
