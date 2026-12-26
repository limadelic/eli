module Eli
  module Local
    module Checks
      module Row
        class Keylen < Check
          ID = 'local/keylen'.freeze

          def self.rule(rules)
            "- A key is 1 to #{rules.words} words."
          end

          def flag?(row)
            key = Key.of(row.text)
            key ? key.split(' ').size > @rules.words : false
          end

          def message(_row)
            max = @rules.words
            "key has more than #{max} words, use #{max} or less"
          end
        end
      end
    end
  end
end
