module Eli
  module Local
    module Checks
      class Check
        LOCALS = '## Locals'.freeze
        RILEY = '## Riley'.freeze
        BEFORE = '(?<![a-z0-9_])'.freeze
        AFTER = '(?![a-z0-9_])'.freeze

        def self.word(words)
          /#{BEFORE}(?:#{words})#{AFTER}/
        end

        def initialize(rules)
          @rules = rules
        end

        def hits(rows)
          rulings(rows).filter_map do |row|
            hit(row, message(row)) if flag?(row)
          end
        end

        private

        def rulings(rows)
          rows.select(&:ruled?).reject { |row| row.owner == LOCALS }
        end

        def folded(row)
          row.text.downcase(:ascii)
        end

        def hit(row, text)
          Hit.new(line: row.line, id: self.class::ID, text:)
        end
      end
    end
  end
end
