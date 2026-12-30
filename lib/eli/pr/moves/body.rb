module Eli
  module Pr
    module Moves
      class Body
        def initialize(text)
          @text = text
        end

        def lines
          @lines ||= cut(@text.lines.map(&:strip).reject(&:empty?))
        end

        def tally
          @tally ||= lines.tally
        end

        private

        def cut(lines)
          wrappers = lines.count { |line| wrapper?(line) }
          kept = lines.reject { |line| wrapper?(line) }
          wrappers.times { kept.pop if kept.last == 'end' }
          kept
        end

        def wrapper?(line)
          line.match?(/\Amodule \S/)
        end
      end
    end
  end
end
