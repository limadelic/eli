require_relative 'line'
require_relative 'scenario'
require_relative 'step'

module Eli
  module Cukes
    class Reader
      HEAD = /\A(?:Scenario(?: Outline| Template)?|Example):\s*(.*)\z/
      SECTION = /\A(Feature|Rule|Background|Examples):/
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
        elsif (match = SECTION.match(text)) then section(number, match[1])
        elsif (match = STEP.match(text)) then step(number, match[1])
        elsif (match = ROW.match(text)) then row(number, match[1].strip)
        end
      end

      def section(number, word)
        case word
        when 'Background' then start(number, 'Background', true)
        when 'Examples' then @step = nil
        else reset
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

      def start(number, name, background = false)
        @scenario = Scenario.new(number, name, [], [], background)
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
        if @step
          @step.output << Line.new(number, text)
        elsif @scenario
          @scenario.examples << text
        end
      end
    end
  end
end
