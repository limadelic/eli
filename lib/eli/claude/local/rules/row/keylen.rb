require_relative '../check'
module Eli
  module Claude
    module Local
      module Rules
        module Row
          class Keylen < Check
            ID = 'local/keylen'.freeze

            def self.rule(texts)
              "- A key is 1 to #{texts.words} words."
            end

            def flag?(row)
              key = Key.of(row.text)
              return false if key.nil? || Key.dated?(row.text)

              key.split(' ').size > @template.words
            end

            def message(_row)
              max = @template.words
              "key has more than #{max} words, use #{max} or less"
            end
          end
        end
      end
    end
  end
end
