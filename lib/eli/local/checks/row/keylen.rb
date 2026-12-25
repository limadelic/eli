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
            "key has more than #{@rules.words} words"
          end
        end
      end
    end
  end
end
