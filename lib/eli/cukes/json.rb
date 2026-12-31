require_relative '../output/finding'

module Eli
  module Cukes
    class Json
      Finding = Output::Finding
      KEY = /"[^"]*"\s*:/
      TEXT = 'raw JSON, write the words that the user reads'

      def initialize(scenarios)
        @scenarios = scenarios
      end

      def findings
        raw.map { |lines| Finding.new(head(lines).line, nil, TEXT) }
      end

      def lines
        raw.flatten.map(&:line)
      end

      private

      def raw
        outputs.select { |lines| raw?(lines) }
      end

      def outputs
        @scenarios.flat_map { |scenario| scenario.steps.map(&:output) }
      end

      def raw?(lines)
        first = head(lines)
        first && first.text.start_with?('{', '[') && keyed?(lines)
      end

      def keyed?(lines)
        lines.any? { |line| KEY.match?(line.text) }
      end

      def head(lines)
        lines.find { |line| !line.text.empty? }
      end
    end
  end
end
