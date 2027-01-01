require_relative '../key'
require_relative '../offense'
module Eli
  module Claude
    module Local
      module Rules
        class Check
          include Key
          LOCALS = '## Locals'.freeze
          RILEY = '## Riley'.freeze
          TODO = '## Todo'.freeze
          RULES = '## Rules'.freeze
          PLANS = '## Plans'.freeze
          SINGLE = '# Locals'.freeze

          def self.word(words)
            /#{BEFORE}(?:#{words})#{AFTER}/
          end

          def self.rule(_texts = nil) = self::RULE

          def initialize(template, file = nil, path = nil)
            @template = template
            @file = file
            @path = path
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

          def not_section(head, use = nil)
            hint = use ? "use #{use}" : 'see eli rules local'
            %("#{head.shown}" is not a section, #{hint})
          end

          def offenses(rows)
            rulings(rows).filter_map do |row|
              offense(row, message(row)) if flag?(row)
            end
          end

          private

          def rulings(rows)
            rows.select(&:ruled?).reject { |row| row.owner == LOCALS }
          end

          def folded(row)
            row.whole.downcase(:ascii)
          end

          def offense(row, text)
            Offense.new(line: row.line, id: self.class::ID, text:)
          end
        end
      end
    end
  end
end
