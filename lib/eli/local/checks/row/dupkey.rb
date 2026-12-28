module Eli
  module Local
    module Checks
      module Row
        def self.dupkey = Dupkey

        class Dupkey < Check
          ID = 'local/dupkey'.freeze
          RULE = '- A key is used one time in its section. ' \
                 'A new ruling with the same key replaces the old line.'

          def self.rule(_rules = nil) = RULE

          def id = ID

          def hits(rows)
            keyed = rows.filter_map { |row| entry(row) }
            keyed.each_with_index.filter_map do |(row, key), at|
              next unless seen?(keyed.first(at), row, key)

              hit(row, "repeats key #{key}, keep one")
            end
          end

          private

          def entry(row)
            key = Key.of(row.text)
            [row, key] if key && !Key.dated?(row.text)
          end

          def seen?(before, row, key)
            before.any? do |other, name|
              other.owner == row.owner && name == key
            end
          end
        end
      end
    end
  end
end
