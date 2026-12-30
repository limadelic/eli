require_relative 'check'
module Eli
  module Claude
    module Local
      module Rules
        class Swear < Check
          ID = 'local/swear'.freeze
          RULE = '- A ruling has no swearing.'

          def initialize(texts, *)
            super
            names = texts.swears.map { |name| name.downcase(:ascii) }
            names = names.map { |name| Regexp.escape(name) }
            @pattern = self.class.word(names.join('|')) if names.any?
          end

          def flag?(row)
            @pattern&.match?(folded(row))
          end

          def message(_row)
            'has a swear word, cut it'
          end
        end
      end
    end
  end
end
