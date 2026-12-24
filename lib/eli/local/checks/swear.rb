module Eli
  module Local
    module Checks
      class Swear < Check
        ID = 'local/swear'.freeze

        def initialize(rules, *)
          super
          names = rules.swears.map { |name| Regexp.escape(name) }
          @pattern = self.class.word(names.join('|'))
        end

        def flag?(row)
          @pattern.match?(folded(row))
        end

        def message(_row)
          'has a swear word'
        end
      end
    end
  end
end
