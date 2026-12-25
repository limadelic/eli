module Eli
  module Local
    module Checks
      class Linelen < Check
        ID = 'local/linelen'.freeze

        def self.rule(rules)
          names = rules.bulleted.keys.map { |key| key.delete_prefix('## ') }
          chars = rules.bulleted.values.first['chars']
          "- A row in #{names.join(' or ')} has #{chars} characters or fewer."
        end

        def flag?(row)
          chars = limit(row)
          chars && row.size > chars
        end

        def message(row)
          "over #{limit(row)} characters"
        end

        private

        def limit(row)
          @rules.bulleted.dig(row.owner, 'chars')
        end
      end
    end
  end
end
