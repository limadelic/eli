require_relative '../../../output/finding'

module Eli
  module Claude
    module Md
      module Limits
        class Bullets
          Finding = Output::Finding
          def self.whole?
            false
          end

          def self.keys(_value)
            { 'mark' => :text, 'max' => :number, 'chars' => :number }
          end

          def initialize(region, rules)
            @region = region
            @rules = rules
          end

          def findings
            marks + maxes + chars
          end

          private

          def marks
            return [] unless @rules.key?('mark')

            wrong_marks(@rules['mark'])
          end

          def wrong_marks(want)
            @region.bullets.filter_map do |bullet|
              next if bullet.mark == want

              finding(bullet.line, "mark #{bullet.mark} is not #{want}")
            end
          end

          def maxes
            return [] unless @rules.key?('max')

            over(top, @rules['max'])
          end

          def over(bullets, want)
            return [] unless bullets.size > want

            [finding(bullets[want].line, "bullets #{bullets.size} > #{want}")]
          end

          def chars
            return [] unless @rules.key?('chars')

            @region.bullets.filter_map { |bullet| char(bullet) }
          end

          def char(bullet)
            want = @rules['chars']
            return unless bullet.text.size > want

            finding(bullet.line, "chars #{bullet.text.size} > #{want}")
          end

          def top
            depth = @region.bullets.map(&:depth).min
            @region.bullets.select { |bullet| bullet.depth == depth }
          end

          def finding(line, text)
            Finding.new(line, @region.name, text)
          end
        end
      end
    end
  end
end
