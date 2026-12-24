module Eli
  module Checks
    class Bullets
      def initialize(document, rules)
        @document = document
        @rules = rules
      end

      def faults
        @document.regions.flat_map { |region| region_faults(region) }
      end

      private

      def region_faults(region)
        mark_faults(region) + max_faults(region) + chars_faults(region)
      end

      def mark_faults(region)
        return [] unless @rules.key?('mark')

        want = @rules['mark']
        region.bullets.reject { |bullet| bullet.mark == want }.map do |bullet|
          fault(region, bullet.line, "mark #{bullet.mark} is not #{want}")
        end
      end

      def max_faults(region)
        return [] unless @rules.key?('max')

        over(region, top(region), @rules['max'])
      end

      def over(region, bullets, want)
        return [] unless bullets.size > want

        text = "bullets #{bullets.size} > #{want}"
        [fault(region, bullets[want].line, text)]
      end

      def chars_faults(region)
        return [] unless @rules.key?('chars')

        region.bullets.filter_map { |bullet| chars_fault(region, bullet) }
      end

      def chars_fault(region, bullet)
        want = @rules['chars']
        return unless bullet.text.size > want

        fault(region, bullet.line, "chars #{bullet.text.size} > #{want}")
      end

      def top(region)
        depth = region.bullets.map(&:depth).min
        region.bullets.select { |bullet| bullet.depth == depth }
      end

      def fault(region, line, text)
        "#{@document.label}:#{line} #{[region.name, text].compact.join(' ')}"
      end
    end
  end
end
