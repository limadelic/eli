require_relative '../output/finding'
require_relative 'row'

module Eli
  module Cukes
    class Json
      Finding = Output::Finding
      START = /\A\s*[{\[](?:\s*["{\[]|\s*\z)/
      KEY = /"[^"]*"\s*:/
      INLINE = /\{\s*"[^"]*"\s*:/
      TEXT = 'raw JSON, write the words that the user reads'

      def initialize(scenarios)
        @scenarios = scenarios
      end

      def findings
        raw.map { |lines| Finding.new(start(lines).line, nil, TEXT) } +
          inline.map { |row| Finding.new(row.line, nil, TEXT) }
      end

      def lines
        raw_lines + inline.map(&:line)
      end

      private

      def raw
        outputs.select { |lines| start(lines) }
      end

      def raw_lines
        raw.flatten.map(&:line)
      end

      def inline
        Row.all(@scenarios).select do |row|
          INLINE.match?(row.text) && !raw_lines.include?(row.line)
        end
      end

      def outputs
        @scenarios.flat_map { |scenario| scenario.steps.map(&:output) }
      end

      def start(lines)
        index = lines.each_index.find do |i|
          START.match?(lines[i].text) && keyed?(lines.drop(i + 1))
        end
        index && lines[index]
      end

      def keyed?(lines)
        lines.any? { |line| KEY.match?(line.text) }
      end
    end
  end
end
