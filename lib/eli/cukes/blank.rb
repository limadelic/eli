require_relative '../output/finding'

module Eli
  module Cukes
    class Blank
      Finding = Output::Finding
      START = 'empty line at the start of the output, cut it'
      FINISH = 'empty line at the end of the output, cut it'

      def initialize(scenarios)
        @scenarios = scenarios
      end

      def findings
        outputs.flat_map { |output| edges(output) }
      end

      private

      def outputs
        @scenarios.flat_map { |scenario| scenario.steps.map(&:output) }
      end

      def edges(output)
        return [] if output.empty?

        marks = [[output.first, START]]
        marks << [output.last, FINISH] if output.size > 1
        marks.select { |line, _| blank?(line) }
          .map { |line, text| Finding.new(line.line, nil, text) }
      end

      def blank?(line) = line.text.strip.empty?
    end
  end
end
