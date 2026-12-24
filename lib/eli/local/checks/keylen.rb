module Eli
  module Local
    module Checks
      class Keylen < Check
        ID = 'local/keylen'.freeze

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
