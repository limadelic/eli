module Eli
  module Kinds
    module Local
      module Checks
        class Check
          LOCALS = '## Locals'.freeze
          RILEY = '## Riley'.freeze
          TODO = '## Todo'.freeze
          RULES = '## Rules'.freeze
          PLANS = '## Plans'.freeze
          SINGLE = '# Locals'.freeze
          BEFORE = '(?<![a-z0-9_])'.freeze
          AFTER = '(?![a-z0-9_])'.freeze

          def self.word(words)
            /#{BEFORE}(?:#{words})#{AFTER}/
          end

          def self.rule(_rules = nil) = self::RULE

          def initialize(rules, kind = nil, file = nil)
            @rules = rules
            @kind = kind
            @file = file
          end

          def wide? = false

          def lines(rows, key)
            rows.select do |row|
              row.ruled? && row.text.match?(/\A- #{key}: \S/)
            end
          end

          def choice(list)
            quoted = list.map { |name| %("#{name}") }
            "#{quoted[0...-1].join(', ')} or #{quoted.last}"
          end

          def not_section(head, use)
            %("#{head.shown}" is not a section, use #{use})
          end

          def findings(rows)
            rulings(rows).filter_map do |row|
              finding(row, message(row)) if flag?(row)
            end
          end

          private

          def rulings(rows)
            rows.select(&:ruled?).reject { |row| row.owner == LOCALS }
          end

          def folded(row)
            row.whole.downcase(:ascii)
          end

          def finding(row, text)
            Finding.new(line: row.line, id: self.class::ID, text:)
          end
        end
      end
    end
  end
end
