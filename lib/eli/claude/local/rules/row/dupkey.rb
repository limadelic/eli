require_relative '../check'
module Eli
  module Claude
    module Local
      module Rules
        module Row
          class Dupkey < Check
            ID = 'local/dupkey'.freeze
            RULE = '- A key is used one time in its section. ' \
                   'A new ruling with that key replaces the old one.'

            def offenses(rows)
              keyed = rows.filter_map { |row| entry(row) }
              keyed.each_with_index.filter_map do |(row, key), at|
                next unless seen?(keyed.first(at), row, key)

                offense(row, "repeats key #{key}, cut the old one")
              end
            end

            private

            def entry(row)
              key = Key.of(row.text)
              [row, key] if key && !Key.dated?(row.text)
            end

            def seen?(before, row, key)
              before.any? do |other, name|
                other.owner == row.owner && name.casecmp?(key)
              end
            end
          end
        end
      end
    end
  end
end
