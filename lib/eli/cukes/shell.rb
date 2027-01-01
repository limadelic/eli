require_relative '../output/command'
require_relative '../output/error'
require_relative '../output/finding'

module Eli
  module Cukes
    class Shell
      Finding = Output::Finding
      Error = Output::Error
      Command = Output::Command
      Missing = Command::Missing
      NoBash = Class.new(Error)
      TEXT = 'is not a command, > runs a command'

      def initialize(scenarios)
        @scenarios = scenarios
        @seen = {}
      end

      def findings
        lines.filter_map do |line, text|
          next if parses?(text)

          Finding.new(line, nil, "#{name(text)} #{TEXT}")
        end
      end

      private

      def lines
        @scenarios.flat_map do |scene|
          scene.steps.select(&:command?).flat_map do |step|
            cases(scene, step)
          end
        end
      end

      def cases(scene, step)
        line = step.text.delete_prefix('> ')
        return [[step.line, line]] if scene.tables.empty?

        scene.tables.flat_map { |table| rows(table, line) }
      end

      def rows(table, line)
        head, *body = table
        body.map { |row| [row.line, fill(line, head.text, row.text)] }
      end

      def fill(line, names, cells)
        pairs = names.zip(cells).to_h
        line.gsub(/<([^<>]*)>/) do
          pairs.fetch(Regexp.last_match(1), Regexp.last_match(0))
        end
      end

      def parses?(text)
        return false if text.include?("\0")

        @seen.fetch(text) { @seen[text] = ask(text) }
      end

      def ask(text)
        result = Command.run(['bash', '-n', '-c', text])
        raise NoBash, 'bash is not installed' if result.last.is_a?(Missing)

        result.last.success?
      end

      def name(text)
        word = text[/\A[^\s(]*/]
        text[word.size] == '(' ? "#{word}(...)" : word
      end
    end
  end
end
