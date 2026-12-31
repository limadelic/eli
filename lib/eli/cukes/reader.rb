require_relative 'line'
require_relative 'scenario'
require_relative 'step'

module Eli
  module Cukes
    class Reader
      HEAD = /\A(?:Scenario(?: Outline| Template)?|Example):\s*(.*)\z/
      RESET = /\A(?:Feature|Rule|Background|Examples):/
      STEP = /\A(?:\*|Given|When|Then|And|But) (.*)\z/
      ROW = /\A\|(.*)\|\z/
      MARKS = ['"""', '```'].freeze

      attr_reader :scenarios

      def initialize(lines)
        @scenarios = []
        @scenario = nil
        @step = nil
        @mark = nil
        lines.each_with_index { |raw, index| read(raw, index + 1) }
      end

      private

      def read(raw, number)
        return doc_line(raw, number) if @mark

        text = raw.strip
        mark = MARKS.find { |m| text.start_with?(m) }
        return open_doc(mark) if mark

        read_text(text, number)
      end

      def read_text(text, number)
        if (match = HEAD.match(text)) then start(number, match[1])
        elsif RESET.match?(text) then reset
        elsif (match = STEP.match(text)) then step(number, match[1])
        elsif (match = ROW.match(text)) then row(number, match[1].strip)
        end
      end

      def doc_line(raw, number)
        if raw.strip == @mark
          @mark = nil
        else
          @output << Line.new(number, raw.strip)
        end
      end

      def open_doc(mark)
        @mark = mark
        @output = @step ? @step.output : []
      end

      def start(number, name)
        @scenario = Scenario.new(number, name, [])
        @scenarios << @scenario
        @step = nil
      end

      def reset
        @scenario = nil
        @step = nil
      end

      def step(number, text)
        @step = Step.new(number, text, [])
        @scenario.steps << @step if @scenario
      end

      def row(number, text)
        @step.output << Line.new(number, text) if @step
      end
    end
  end
end
