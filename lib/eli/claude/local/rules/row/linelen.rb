require_relative '../check'
module Eli
  module Claude
    module Local
      module Rules
        module Row
          class Linelen < Check
            ID = 'local/linelen'.freeze

            def self.rule(texts)
              groups = texts.bulleted.group_by { |_, body| body['chars'] }
              text = groups.map { |chars, pairs| sentence(chars, pairs) }
              "- #{text.join(' ')}"
            end

            def self.sentence(chars, pairs)
              names = pairs.map { |key, _| key.delete_prefix('## ') }
              "A row in #{names.join(' or ')} has #{chars} characters or fewer."
            end

            def flag?(row)
              chars = limit(row)
              chars && row.size > chars
            end

            def message(row)
              "over #{limit(row)} characters, cut #{row.size - limit(row)}"
            end

            private

            def rulings(rows)
              rows.select(&:ruled?)
            end

            def limit(row)
              @template.bulleted.dig(row.owner, 'chars')
            end
          end
        end
      end
    end
  end
end
